import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/services/biometric_service.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/presentation/cycle/local_cycle_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:local_auth/local_auth.dart';

class _CredentialPrompt implements BiometricPlatform {
  final prompts = StreamController<Completer<bool>>();

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required bool biometricOnly,
    required bool persistAcrossBackgrounding,
  }) {
    expect(biometricOnly, isFalse);
    expect(persistAcrossBackgrounding, isFalse);
    final result = Completer<bool>();
    prompts.add(result);
    return result.future;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => [];
}

AppDatabase _database(String suffix) => AppDatabase.forUser(
  identity: LocalDatabaseIdentity(
    'local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd928799$suffix',
  ),
  executor: NativeDatabase.memory(),
  syncPolicy: DatabaseSyncPolicy.localOnly,
);

void main() {
  final today = DateTime(2026, 12, 2, 11);

  testWidgets(
    'Cycle stays protected on refusal, retries and locks again after background',
    (tester) async {
      final db = _database('6');
      addTearDown(db.close);
      await tester.runAsync(() async {
        final setup = CycleRepository(
          db,
          authenticate: () async => true,
          clock: () => today,
        );
        final initial = (await setup.openAccess(isCurrent: () => true))!;
        await setup.activate(initial);
        expect(await setup.changeProtection(initial, true), isTrue);
      });
      final device = _CredentialPrompt();
      final prompts = StreamIterator(device.prompts.stream);
      addTearDown(() async {
        await prompts.cancel();
        await device.prompts.close();
      });
      final scope = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          healthDayClockProvider.overrideWithValue(() => today),
          localProfileDeviceAuthProvider.overrideWithValue(
            BiometricService(platform: device),
          ),
        ],
      );
      addTearDown(scope.dispose);
      final semantics = tester.ensureSemantics();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: scope,
          child: const MaterialApp(
            locale: Locale('pt', 'BR'),
            supportedLocales: [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: LocalCycleScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> completePrompt(bool accepted) async {
        await tester.tap(find.text('Abrir acompanhamento'));
        await tester.pump();
        await tester.runAsync(() async {
          expect(
            await prompts.moveNext().timeout(const Duration(seconds: 5)),
            isTrue,
          );
          prompts.current.complete(accepted);
        });
        await tester.pumpAndSettle();
      }

      await completePrompt(false);
      expect(find.textContaining('Acesso bloqueado.'), findsOneWidget);
      expect(find.bySemanticsLabel('Histórico'), findsNothing);
      await completePrompt(true);
      expect(find.text('Meu ciclo'), findsWidgets);
      expect(scope.read(localProfileUnlockedProvider), isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Abrir acompanhamento'), findsOneWidget);
      expect(find.bySemanticsLabel('Histórico'), findsNothing);
      expect(find.text('Meu ciclo'), findsNothing);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('authorized Cycle history removal is scoped and repeatable', () async {
    final a = _database('7');
    final b = _database('8');
    addTearDown(a.close);
    addTearDown(b.close);
    final owner = CycleRepository(
      a,
      authenticate: () async => true,
      clock: () => today,
    );
    final other = CycleRepository(
      b,
      authenticate: () async => true,
      clock: () => today,
    );
    var current = true;
    final ownerAccess = (await owner.openAccess(isCurrent: () => current))!;
    final otherAccess = (await other.openAccess(isCurrent: () => true))!;
    await owner.activate(ownerAccess);
    await other.activate(otherAccess);
    await owner.savePeriod(ownerAccess, '2026-11-21', '2026-11-25');
    await other.savePeriod(otherAccess, '2026-11-19', '2026-11-23');
    expect(
      (await owner.watch(ownerAccess).first).periods.single.startDay,
      '2026-11-21',
    );
    current = false;
    expect(() => owner.deleteHistory(ownerAccess), throwsStateError);
    final renewed = (await owner.openAccess(isCurrent: () => true))!;
    expect((await owner.watch(renewed).first).periods, hasLength(1));
    await owner.deleteHistory(renewed);
    await owner.deleteHistory(renewed);
    expect((await owner.watch(renewed).first).periods, isEmpty);
    expect(
      (await other.watch(otherAccess).first).periods.single.startDay,
      '2026-11-19',
    );
  });
}
