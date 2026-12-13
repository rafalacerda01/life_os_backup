import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_os/core/theme/life_theme.dart';
import 'package:life_os/core/theme/theme_preference.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/focus/presentation/providers/providers/focus_provider.dart';
import 'package:drift/native.dart';

double contrast(Color a, Color b) {
  final x = Color.alphaBlend(a, b).computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

void main() {
  final plan = StateProvider<PlanLimits>((_) => PlanLimits.free);
  ProviderContainer setup() {
    final c = ProviderContainer(
      overrides: [planLimitsProvider.overrideWith((ref) => ref.watch(plan))],
    );
    addTearDown(c.dispose);
    c.read(themePreferenceProvider);
    return c;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('stable catalog and contrast', () {
    expect(LifeTheme.values.map((t) => t.id), [
      'original',
      'pure_light',
      'midnight_amoled',
      'aurora_borealis',
      'royal_gold',
      'ocean_infinity',
    ]);
    expect(LifeTheme.values.where((t) => t.premium), hasLength(3));
    for (final t in LifeTheme.values) {
      for (final surface in [t.background, t.card]) {
        for (final color in [t.text, t.subtitle, t.secondary]) {
          expect(
            contrast(color, surface),
            greaterThanOrEqualTo(4.5),
            reason: t.id,
          );
        }
        expect(
          contrast(t.accent, surface),
          greaterThanOrEqualTo(3),
          reason: t.id,
        );
      }
      if (t != LifeTheme.original) {
        for (final stop in [t.accent, t.gradient]) {
          expect(
            contrast(t.onAction, stop),
            greaterThanOrEqualTo(4.5),
            reason: t.id,
          );
        }
      }
    }
  });
  test(
    'free offline apply, restart, locked premium, withdrawal and fallback',
    () async {
      final c = setup();
      expect(c.read(themePreferenceProvider), LifeTheme.original);
      final controller = c.read(themePreferenceProvider.notifier);
      for (final t in LifeTheme.values) {
        if (!t.premium) {
          expect(await controller.apply(t), isTrue);
          final reopened = setup();
          await reopened.pump();
          expect(reopened.read(themePreferenceProvider), t);
        } else {
          expect(await controller.apply(t), isFalse);
          c.read(plan.notifier).state = PlanLimits.premium;
          expect(await controller.apply(t), isTrue);
          expect(c.read(themePreferenceProvider), t);
          c.read(plan.notifier).state = PlanLimits.free;
          await c.pump();
          expect(c.read(themePreferenceProvider), LifeTheme.midnight);
          expect(c.read(themeNoticeProvider), isTrue);
        }
      }
    },
  );
  for (final value in [
    '{',
    '{"active":"retired","free":"royal_gold"}',
    '{"active":"ocean_infinity"}',
    42,
  ]) {
    test('safe restore $value', () async {
      SharedPreferences.setMockInitialValues({ThemePreference.key: value});
      final c = setup();
      await c.pump();
      expect(c.read(themePreferenceProvider), LifeTheme.original);
    });
  }
  testWidgets('theme preserves live focus, database, navigation and form', (
    tester,
  ) async {
    final db = AppDatabase.localForTesting(
      identity: LocalDatabaseIdentity(
        'local-v1-0d17c580-a941-4a7b-ab05-b8722bce1fd0',
      ),
      executor: NativeDatabase.memory(),
      readSyntheticPlan: () => PlanLimits.free,
    );
    addTearDown(db.close);
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
      ],
    );
    addTearDown(c.dispose);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            navigatorKey: nav,
            theme: ref.watch(themePreferenceProvider).build(),
            home: const Scaffold(),
            routes: {'/form': (_) => const Scaffold(body: TextField())},
          ),
        ),
      ),
    );
    nav.currentState!.pushNamed('/form');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rascunho');
    final timer = c.read(focusProvider.notifier);
    timer.selectTarget('47', 'Exemplo', FocusTargetType.task);
    timer.setCustomDuration(1);
    timer.startTimer();
    expect(c.read(focusProvider).isRunning, isTrue);
    await c.read(themePreferenceProvider.notifier).apply(LifeTheme.light);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(c.read(focusProvider.notifier), same(timer));
    expect(c.read(databaseProvider), same(db));
    expect(c.read(focusProvider).durationRemaining, lessThan(60));
    expect(find.text('rascunho'), findsOneWidget);
    expect(nav.currentState!.canPop(), isTrue);
    timer.cancelLocalSession();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
