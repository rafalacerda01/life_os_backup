import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/presentation/cycle/local_cycle_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

void main() {
  testWidgets(
    'cycle sections and dated controls remain reachable on narrow large text',
    (tester) async {
      final today = DateTime(2026, 11, 30, 11);
      final db = AppDatabase.localForTesting(
        executor: NativeDatabase.memory(),
        identity: LocalDatabaseIdentity(
          'local-v1-608b9fe7-631e-4c6c-b4c5-51215632baab',
        ),
        readSyntheticPlan: () => PlanLimits.free,
      );
      addTearDown(() => db.close().timeout(const Duration(seconds: 10)));
      await tester.runAsync(() async {
        final repository = CycleRepository(
          db,
          authenticate: () async => true,
          clock: () => today,
        );
        final access = (await repository.openAccess(isCurrent: () => true))!;
        await repository.activate(access);
        for (final (start, end) in [
          ('2026-08-28', '2026-09-01'),
          ('2026-09-25', '2026-09-29'),
          ('2026-10-23', '2026-10-27'),
          ('2026-11-20', '2026-11-24'),
        ]) {
          await repository.savePeriod(access, start, end);
        }
      });

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.resetViewInsets);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            healthDayClockProvider.overrideWithValue(() => today),
          ],
          child: const MaterialApp(
            locale: Locale('pt', 'BR'),
            supportedLocales: [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: LocalCycleScreen(),
          ),
        ),
      );
      Future<void> press(String label) async {
        final finder = find.text(label);
        if (finder.evaluate().isEmpty) {
          final scroll = tester
              .state<ScrollableState>(
                find
                    .descendant(
                      of: find.byType(ListView).first,
                      matching: find.byType(Scrollable),
                    )
                    .first,
              )
              .position;
          if (label == 'Meu ciclo') {
            scroll.jumpTo(0);
            await tester.pumpAndSettle();
          }
          for (
            var attempt = 0;
            finder.evaluate().isEmpty && attempt < 20;
            attempt++
          ) {
            scroll.jumpTo(
              (scroll.pixels + 210).clamp(0.0, scroll.maxScrollExtent),
            );
            await tester.pumpAndSettle();
          }
        }
        expect(finder, findsWidgets, reason: label);
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
        await tester.tap(finder.first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
      }

      await tester.pumpAndSettle();
      await press('Abrir acompanhamento');
      expect(find.text('Meu ciclo'), findsOneWidget);
      await press('Registrar menstruação');
      await press('Início · 30/11/2026');
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      await press('Início · 30/11/2026');
      await press('Meu ciclo');
      await press('Registrar meu dia');
      await press('Moderado');
      await press('Sensível');
      await press('Cólicas');
      await press('Cansaço');
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await press('Salvar registro do dia');
      await press('Meu ciclo');
      await press('Calendário');
      for (final width in [320.0, 360.0, 390.0, 412.0]) {
        tester.view.physicalSize = Size(width, 760);
        for (final scale in [1.0, 1.3, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'calendar $width, scale $scale',
          );
        }
      }
      await tester.tap(find.byTooltip('Próximo mês'));
      await tester.pumpAndSettle();
      expect(find.text('dezembro 2026'), findsOneWidget);
      await tester.tap(find.byTooltip('Próximo mês'));
      await tester.pumpAndSettle();
      expect(find.text('janeiro 2027'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.runAsync(() async {
        final stored = (await db.select(db.cycleDailyRecords).get()).single;
        expect(stored.day, '2026-11-30');
        expect(stored.flow, 'Moderado');
        expect(stored.mood, 'Sensível');
        expect(stored.symptoms, 'Cólicas · Cansaço');
      });
    },
  );
}
