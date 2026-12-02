import 'dart:math' as math;
import 'dart:ui' show SemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/health/data/models/health_model.dart';
import 'package:life_os/features/health/presentation/health_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/health/presentation/widgets/private_cycle_card.dart';

Widget cycleCardFixture({
  required double scale,
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(brightness: brightness),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SizedBox(height: 120),
        PrivateCycleCard(),
        SizedBox(height: 150),
      ],
    ),
  ),
  routes: {
    '/health/cycle': (_) => const Scaffold(body: Text('Rota protegida')),
  },
);

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Widget healthScreenFixture(PlanLimits plan) => ProviderScope(
  overrides: [
    appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
    planLimitsProvider.overrideWithValue(plan),
    healthStreamProvider.overrideWith(
      (ref) => Stream.value(
        HealthModel(
          mood: 'Neutro',
          waterIntakeMl: 1000,
          hasTakenPillToday: false,
          menstrualCycle: const {'lastPeriodDate': '2026-10-16'},
          date: DateTime(2026, 12, 1),
        ),
      ),
    ),
    localWaterGoalProvider.overrideWith((ref) => Stream.value(2000)),
    medicationsStreamProvider.overrideWith((ref) => Stream.value(const [])),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: localAppTheme(fontFamily: 'Roboto'),
    routes: {
      '/health/cycle': (_) => const Scaffold(body: Text('Rota protegida')),
    },
    home: const HealthScreen(),
  ),
);

Future<void> showCycleCard(WidgetTester tester) async {
  final scroll = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(
    find.byType(PrivateCycleCard),
    240,
    scrollable: scroll,
  );
  await tester.ensureVisible(find.text('Acessar meu ciclo'));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, plan) in [
    ('Free', PlanLimits.free),
    ('Premium', PlanLimits.premium),
  ]) {
    testWidgets('Health opens the same private destination on $name', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(healthScreenFixture(plan));
      await tester.pumpAndSettle();
      await showCycleCard(tester);
      expect(find.textContaining('2026-10-16'), findsNothing);
      expect(find.textContaining('Próxima menstruação'), findsNothing);
      await tester.tap(find.text('Acessar meu ciclo'));
      await tester.pumpAndSettle();
      expect(find.text('Rota protegida'), findsOneWidget);
    });
  }

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('private entry at ${width.toInt()} pt and ${scale}x', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 320));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final semantics = tester.ensureSemantics();

        await tester.pumpWidget(cycleCardFixture(scale: scale));
        final card = find.byType(PrivateCycleCard);
        final action = find.widgetWithText(FilledButton, 'Acessar meu ciclo');
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: card, matching: find.byType(Text)),
          findsNWidgets(4),
        );
        expect(find.text('Meu ciclo'), findsOneWidget);
        expect(find.text('Área privada'), findsOneWidget);
        expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        final node = tester.getSemantics(action).getSemanticsData();
        expect(node.label, 'Acessar meu ciclo');
        expect(node.hasAction(SemanticsAction.tap), isTrue);
        semantics.dispose();
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.text('Rota protegida'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets('text and action meet contrast in ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        cycleCardFixture(scale: 1, brightness: brightness),
      );
      final card = find.byType(PrivateCycleCard);
      final gradient =
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: card,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .gradient!;
      for (final label in [
        'Meu ciclo',
        'Seu corpo, seu ritmo.',
        'Área privada',
      ]) {
        final foreground = tester.widget<Text>(find.text(label)).style!.color!;
        for (final background in gradient.colors) {
          expect(
            _contrast(foreground, background),
            greaterThan(4.5),
            reason: label,
          );
        }
      }
      final action = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(
        _contrast(
          action.style!.foregroundColor!.resolve({})!,
          action.style!.backgroundColor!.resolve({})!,
        ),
        greaterThan(4.5),
      );
    });
  }
}
