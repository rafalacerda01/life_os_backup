import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_encryption.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_identity_service.dart';
import 'package:life_os/core/database/session_database_coordinator.dart';
import 'package:life_os/core/database/user_database_factory.dart';
import 'package:life_os/core/db/user_db_key_manager.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/focus/presentation/providers/providers/focus_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';

import '../db/fake_secure_storage.dart';
import '../../features/focus/presentation/providers/focus_local_test.dart'
    show ControlledTimer;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'the Focus timer from a closed encrypted session cannot complete a task in the reopened profile',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lifeos-stage43-focus-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final identity = LocalDatabaseIdentity(
        'local-v1-2ccc5ca8-140d-43c2-9123-411bce650011',
      );
      final storage = FakeSecureStorage();
      final keys = UserDbKeyManager(storage: storage);
      String? marker;
      final sessions = <LocalDeviceSession>[];
      final containers = <ProviderContainer>[];
      addTearDown(() async {
        for (final container in containers.reversed) container.dispose();
        for (final session in sessions.reversed) await session.dispose();
      });
      final factory = UserDatabaseFactory(
        directoryProvider: () async => directory,
        keyManager: keys,
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );
      LocalDeviceSession session() {
        final value = LocalDeviceSession(
          identityService: LocalInstallationIdentityService(
            documentsDirectory: () async => directory,
            newId: () => identity.uid,
            readSavedId: () async => marker,
            writeSavedId: (id) async => marker = id,
            assertFreshInstall: () async {},
          ),
          openDatabase: factory.open,
          clearKeyCache: keys.clearCache,
        );
        sessions.add(value);
        return value;
      }

      final timers = <ControlledTimer>[];
      ProviderContainer scope(AppDatabase database) {
        final value = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(database),
            appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
            focusPeriodicTimerFactoryProvider.overrideWithValue((
              period,
              callback,
            ) {
              final timer = ControlledTimer(callback);
              timers.add(timer);
              return timer;
            }),
          ],
        );
        containers.add(value);
        return value;
      }

      final firstSession = session();
      final first = await firstSession.open();
      final before = scope(first);
      await before
          .read(tasksRepositoryProvider)
          .addTask('Tarefa sintética de Foco', 'low');
      final target = (await first.select(first.taskTable).get()).single;
      void begin(ProviderContainer container) {
        final controller = container.read(focusProvider.notifier);
        controller.selectTarget(target.id, target.title, FocusTargetType.task);
        controller.setCustomDuration(1);
        controller.startTimer();
      }

      begin(before);
      final previousTick = timers.single;
      previousTick.fire(12);
      await firstSession.dispose();
      expect(
        firstSession.requirePrepared,
        throwsA(isA<SessionDatabaseUnavailable>()),
      );

      final reopened = await session().open();
      final after = scope(reopened);
      expect(reopened.identity, first.identity);
      expect(reopened, isNot(same(first)));
      final beforeReported = before.listen(focusProvider, (_, _) {});
      previousTick.fire(60);
      await before.pump();
      beforeReported.close();
      expect(await reopened.select(reopened.focusLogs).get(), isEmpty);
      expect(
        (await reopened.select(reopened.taskTable).get()).single.isCompleted,
        isFalse,
      );

      begin(after);
      previousTick.fire(61);
      final completion = after.listen(focusProvider, (_, _) {});
      timers.last.fire(60);
      final settled = Stream<FocusState>.multi((controller) {
        final subscription = after.listen(
          focusProvider,
          (_, value) => controller.add(value),
          fireImmediately: true,
        );
        controller.onCancel = subscription.close;
      });
      await settled
          .firstWhere((state) => state.isBreak)
          .timeout(const Duration(seconds: 5));
      completion.close();
      final log = (await reopened.select(reopened.focusLogs).get()).single;
      expect((log.targetId, log.durationSeconds), (target.id, 60));
      expect(
        (await reopened.select(reopened.taskTable).get()).single.isCompleted,
        isTrue,
      );
      expect(await reopened.select(reopened.syncQueueTable).get(), isEmpty);
      expect(
        DatabaseEncryptionBootstrap.hasPlaintextHeader(
          identity.fileIn(directory),
        ),
        isFalse,
      );
    },
  );
}
