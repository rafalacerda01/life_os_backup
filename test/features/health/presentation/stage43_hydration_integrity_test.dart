import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:life_os/features/health/data/models/health_model.dart';
import 'package:life_os/features/health/data/repositories/health_repository.dart';
import 'package:life_os/features/health/presentation/health_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';

void main() {
  final identity = LocalDatabaseIdentity(
    'local-v1-2ccc5ca8-140d-43c2-9123-411bce650010',
  );

  test(
    'local hydration preserves excess, reading history and the Home score cap',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'lifeos-stage43-hydration-',
      );
      addTearDown(() => folder.delete(recursive: true));
      final file = identity.fileIn(folder);
      AppDatabase open() => AppDatabase.forUser(
        identity: identity,
        executor: NativeDatabase(file),
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );
      var now = DateTime(2026, 12, 2, 10);
      final first = open();
      try {
        final repository = HealthRepository.local(first, now: () => now);
        expect(await repository.watchLocalWaterGoal().first, 3000);
        await expectLater(repository.setLocalWaterGoal(0), throwsArgumentError);
        expect(await repository.watchLocalWaterGoal().first, 3000);
        await repository.setLocalWaterGoal(2000);
        await repository.updateMood('Neutro');
        await Future.wait([for (var i = 0; i < 7; i++) repository.addWater()]);
        final score = DashboardRepository();
        Future<double> sample() async => score
            .generateDashboard(
              transactions: [],
              studyData: null,
              healthData: await repository.getHealthStream().first,
              taskList: [],
              medicationsList: [],
              waterGoalMl: await repository.watchLocalWaterGoal().first,
            )
            .healthScore;

        expect((await repository.getHealthStream().first).waterIntakeMl, 1750);
        expect(await sample(), closeTo(73.75, 0.01));
        final changes = StreamIterator(repository.getHealthStream());
        try {
          expect(await changes.moveNext(), isTrue);
          expect(changes.current.waterIntakeMl, 1750);
          await repository.addWater();
          expect(await changes.moveNext(), isTrue);
          expect(changes.current.waterIntakeMl, 2000);
          expect(await sample(), 80);
          await repository.addWater();
          expect(await changes.moveNext(), isTrue);
          expect(changes.current.waterIntakeMl, 2250);
          expect(await sample(), 80);
        } finally {
          await changes.cancel();
        }
        await repository.setLocalWaterGoal(2500);
        expect(await sample(), 75);
        expect(await first.select(first.syncQueueTable).get(), isEmpty);
      } finally {
        await first.close();
      }
      final reopened = open();
      try {
        final repository = HealthRepository.local(reopened, now: () => now);
        expect(await repository.watchLocalWaterGoal().first, 2500);
        expect((await repository.getHealthStream().first).waterIntakeMl, 2250);
        now = now.add(const Duration(days: 1));
        expect((await repository.getHealthStream().first).waterIntakeMl, 0);
        await repository.addWater();
        final history = await reopened.select(reopened.healthEntries).get();
        expect(
          history.map((entry) => entry.waterIntakeMl),
          unorderedEquals([2250, 250]),
        );
      } finally {
        await reopened.close();
      }
    },
  );

  testWidgets(
    'Health keeps the real total visible while progress stops at 100 percent',
    (tester) async {
      await initializeDateFormatting('pt_BR');
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final volume = ValueNotifier(1750);
      addTearDown(volume.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder(
          valueListenable: volume,
          builder: (context, current, _) => ProviderScope(
            key: ValueKey(current),
            overrides: [
              appRuntimeModeProvider.overrideWithValue(
                AppRuntimeMode.localFirst,
              ),
              planLimitsProvider.overrideWithValue(PlanLimits.free),
              localWaterGoalProvider.overrideWith((ref) => Stream.value(2000)),
              medicationsStreamProvider.overrideWith(
                (ref) => Stream.value(const []),
              ),
              healthStreamProvider.overrideWith(
                (ref) => Stream.value(
                  HealthModel(
                    mood: '—',
                    waterIntakeMl: current,
                    hasTakenPillToday: false,
                    date: DateTime(2026, 12, 2),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: localAppTheme(fontFamily: 'Roboto'),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!,
              ),
              home: const HealthScreen(),
            ),
          ),
        ),
      );
      for (final (ml, percent, fraction) in [
        (1750, '88%', .875),
        (2000, '100%', 1.0),
        (2250, '100%', 1.0),
      ]) {
        volume.value = ml;
        await tester.pumpAndSettle();
        final indicator = find.byWidgetPredicate(
          (widget) =>
              widget is LinearProgressIndicator && widget.minHeight == 11,
        );
        await tester.scrollUntilVisible(
          indicator,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<LinearProgressIndicator>(indicator).value,
          fraction,
        );
        expect(find.text(percent), findsWidgets);
        expect(find.text('$ml ml registrados'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
