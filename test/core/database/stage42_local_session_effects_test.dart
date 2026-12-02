import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/database_encryption.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_identity_service.dart';
import 'package:life_os/core/database/local_mutation_gate.dart';
import 'package:life_os/core/database/local_profile_bootstrap_journal.dart';
import 'package:life_os/core/database/session_database_coordinator.dart';
import 'package:life_os/core/database/user_database_factory.dart';
import 'package:life_os/core/db/user_db_key_manager.dart';
import 'package:life_os/features/checkin/data/repositories/checkin_repository.dart';

import '../db/fake_secure_storage.dart';

class _LocalFixture {
  _LocalFixture(this.directory, this.identity);

  final Directory directory;
  final LocalDatabaseIdentity identity;
  final storage = FakeSecureStorage();
  late final keys = UserDbKeyManager(storage: storage);
  String? _id;

  LocalDeviceSession session() => LocalDeviceSession(
    identityService: LocalInstallationIdentityService(
      readSavedId: () async => _id,
      writeSavedId: (id) async => _id = id,
      newId: () => identity.uid,
      documentsDirectory: () async => directory,
      assertFreshInstall: () async {},
    ),
    openDatabase: UserDatabaseFactory(
      directoryProvider: () async => directory,
      keyManager: keys,
      syncPolicy: DatabaseSyncPolicy.localOnly,
    ).open,
    clearKeyCache: keys.clearCache,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_LocalFixture> fixture(String uid) async {
    final directory = await Directory.systemTemp.createTemp('lifeos-stage42-');
    addTearDown(() => directory.delete(recursive: true));
    return _LocalFixture(directory, LocalDatabaseIdentity(uid));
  }

  Future<void> save(CheckInRepository repo, double energy) =>
      repo.saveDailyMetrics(energy: energy, focus: 4, motivation: 3);

  test(
    'late Check-in work is refused after close and stays refused after reopening',
    () async {
      final local = await fixture(
        'local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd9287993',
      );
      final oldSession = local.session();
      final old = await oldSession.open();
      final oldRepo = CheckInRepository.local(old);
      final started = Completer<void>();
      final resume = Completer<void>();
      addTearDown(() async {
        if (!resume.isCompleted) resume.complete();
        await oldSession.dispose();
      });
      await save(oldRepo, 2);
      final lateTicket = old.localMutations.capture();
      final pending = old.localMutations.run(() async {
        started.complete();
        await resume.future;
        await save(oldRepo, 5);
      }, ticket: lateTicket);
      final rejected = expectLater(
        pending,
        throwsA(isA<LocalMutationUnavailable>()),
      );
      await started.future;
      final stopped = oldSession.dispose();
      expect(
        oldSession.requirePrepared,
        throwsA(isA<SessionDatabaseUnavailable>()),
      );
      resume.complete();
      await rejected;
      await stopped;

      final newSession = local.session();
      final reopened = await newSession.open();
      addTearDown(newSession.dispose);
      expect(reopened.identity, old.identity);
      expect(reopened, isNot(same(old)));
      final repo = CheckInRepository.local(reopened);
      expect((await repo.watchCheckIns().first).single.energy, 2);
      await expectLater(
        reopened.localMutations.run(() => save(repo, 5), ticket: lateTicket),
        throwsA(isA<LocalMutationUnavailable>()),
      );
      await save(repo, 4);
      expect((await repo.watchCheckIns().first).single.energy, 4);
      expect(await reopened.select(reopened.syncQueueTable).get(), isEmpty);
      expect(
        DatabaseEncryptionBootstrap.hasPlaintextHeader(
          local.identity.fileIn(local.directory),
        ),
        isFalse,
      );
    },
  );

  test(
    'unavailable key preserves journal, encrypted data and an independent profile',
    () async {
      final a = await fixture('local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd9287994');
      final b = await fixture('local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd9287995');
      final first = a.session();
      final second = b.session();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await save(CheckInRepository.local(await first.open()), 2);
      final otherDatabase = await second.open();
      final otherRepo = CheckInRepository.local(otherDatabase);
      await save(otherRepo, 4);
      await first.dispose();
      expect(a.identity.namespace, isNot(b.identity.namespace));
      expect(a.identity.keyAlias, isNot(b.identity.keyAlias));

      final file = a.identity.fileIn(a.directory);
      final before = await file.readAsBytes();
      final journal = a.storage.values[LocalProfileBootstrapJournal.storageKey];
      expect(journal, isNotNull);
      a.storage.beforeRead = (key) async {
        if (key == a.identity.keyAlias)
          throw StateError('synthetic-key-unavailable');
      };
      final attempt = a.session();
      addTearDown(attempt.dispose);
      await expectLater(attempt.open(), throwsStateError);
      expect(
        attempt.requirePrepared,
        throwsA(isA<SessionDatabaseUnavailable>()),
      );
      expect(
        a.storage.values[LocalProfileBootstrapJournal.storageKey],
        journal,
      );
      expect(a.storage.deletes, isEmpty);
      expect(await file.readAsBytes(), orderedEquals(before));
      expect((await otherRepo.watchCheckIns().first).single.energy, 4);

      a.storage.beforeRead = null;
      final recovered = CheckInRepository.local(await attempt.open());
      expect((await recovered.watchCheckIns().first).single.energy, 2);
      expect((await otherRepo.watchCheckIns().first).single.energy, 4);
    },
  );
}
