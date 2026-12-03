import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/health/data/models/health_model.dart';
import 'package:life_os/features/health/presentation/health_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('registered mood fits at $width dp and $scale×', (
        tester,
      ) async {
        final mood = scale == 1.0 ? 'Bem' : 'Muito cansado e com pouca energia';
        final label = 'Estado registrado: $mood';
        await initializeDateFormatting('pt_BR');
        await tester.binding.setSurfaceSize(Size(width, 780));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final semantics = tester.ensureSemantics();

        await tester.pumpWidget(
          ProviderScope(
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
                    mood: mood,
                    waterIntakeMl: 1750,
                    hasTakenPillToday: false,
                    date: DateTime(2026, 12, 3),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: localAppTheme(fontFamily: 'Roboto'),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const HealthScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final status = find.text(label);
        await tester.scrollUntilVisible(
          status,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(status, findsOneWidget);
        expect(tester.getRect(status).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(status).right, lessThanOrEqualTo(width));
        expect(tester.widget<Text>(status).maxLines, isNull);
        expect(find.bySemanticsLabel(label), findsOneWidget);
        semantics.dispose();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
