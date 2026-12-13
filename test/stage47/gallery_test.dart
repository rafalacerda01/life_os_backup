import 'package:life_os/features/home/presentation/screens/local_navigation_screen.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';
import 'package:life_os/features/settings/presentation/local_support_screen.dart';
import 'package:life_os/features/settings/presentation/local_navigation_settings_screen.dart';
import 'package:life_os/features/analytics/presentation/analytics_screen.dart';
import 'package:life_os/features/health/presentation/health_screen.dart';
import 'package:life_os/features/health/presentation/cycle/local_cycle_screen.dart';
import 'package:life_os/features/focus/presentation/providers/screens/focus_screen.dart';
import 'package:life_os/features/tasks/presentation/tasks_screen.dart';
import 'package:life_os/features/finance/presentation/finance_screen.dart';
import 'package:life_os/features/goals/presentation/goals_screen.dart';
import 'package:life_os/features/study/presentation/study_screen.dart';
import 'package:life_os/core/theme/life_theme.dart';
import 'package:life_os/core/theme/theme_preference.dart';
import 'package:life_os/features/settings/presentation/theme_studio.dart';
import 'package:life_os/features/study/presentation/screens/revisar_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/life_motion.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/analytics/presentation/local_analytics.dart';
import 'package:life_os/features/checkin/presentation/checkin_screen.dart';
import 'package:life_os/features/habits/presentation/habits_screen.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/home/presentation/screens/daily_score_panel.dart';
import 'package:life_os/features/home/presentation/screens/home_screen.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/market/presentation/market_screen.dart';
import 'package:life_os/features/notifications/data/repositories/local_notification_inbox.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';
import 'package:life_os/features/notifications/presentation/screens/local_notification_center_screen.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';
import 'package:life_os/features/tasks/data/services/local_task_reminder.dart';
import 'package:life_os/features/tasks/presentation/local_task_reminder_screen.dart';

import '../core/db/fake_secure_storage.dart';

class _Reminder implements TaskReminder {
  @override
  Future<TaskReminderStatus> status() async =>
      (minuteOfDay: 570, needsRecovery: false);
  @override
  Future<bool> create(int minuteOfDay) async => true;
  @override
  Future<void> remove() async {}
}

void main() {
  var palette = LifeTheme.original;
  const evidence = String.fromEnvironment('STAGE47_EVIDENCE');
  const materialFonts = String.fromEnvironment('STAGE47_FONT_CACHE');
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    if (evidence.isEmpty) return;
    Future<ByteData> font(String name) async =>
        ByteData.sublistView(await File('$materialFonts/$name').readAsBytes());
    await (FontLoader('Stage47Roboto')
          ..addFont(font('roboto-regular.ttf'))
          ..addFont(font('roboto-medium.ttf'))
          ..addFont(font('roboto-bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(font('materialicons-regular.otf'))).load();
  });
  const surfaceKey = ValueKey('stage47-render');
  final today = DateTime(2026, 12, 13, 12);
  final identity = LocalDatabaseIdentity(
    'local-v1-0d17c580-a941-4a7b-ab05-b8722bce1fd0',
  );

  AppDatabase database() {
    final db = AppDatabase.localForTesting(
      executor: NativeDatabase.memory(),
      identity: identity,
      readSyntheticPlan: () => PlanLimits.free,
    );
    addTearDown(() => db.close().timeout(const Duration(seconds: 5)));
    return db;
  }

  Future<void> capture(WidgetTester tester, String name) async {
    if (evidence.isEmpty) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(surfaceKey),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      try {
        final raw = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '$evidence/$name.png',
        ).writeAsBytes(raw!.buffer.asUint8List());
      } finally {
        image.dispose();
      }
    });
  }

  void viewport(WidgetTester tester, Size size, [double scale = 1]) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
  }

  Future<void> mount(WidgetTester tester, AppDatabase db, Widget screen) async {
    final storage = LocalProfileSettingsStore(
      identity,
      storage: FakeSecureStorage(),
    );
    await storage.write(
      const LocalProfileSettings(displayName: 'Perfil sintético'),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: surfaceKey,
        child: ProviderScope(
          overrides: [
            appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
            databaseProvider.overrideWithValue(db),
            localProfileSettingsStoreProvider.overrideWithValue(storage),
            localTaskReminderProvider.overrideWithValue(_Reminder()),
            healthDayClockProvider.overrideWithValue(() => today),
            localInboxClockProvider.overrideWithValue(() => today),
          ],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme:
                  (screen is ThemeStudio
                          ? ref.watch(themePreferenceProvider)
                          : palette)
                      .build(
                        fontFamily: evidence.isEmpty ? null : 'Stage47Roboto',
                      )
                      .copyWith(
                        platform: TargetPlatform.android,
                        pageTransitionsTheme: const PageTransitionsTheme(
                          builders: {
                            TargetPlatform.android: LifePageTransitions(),
                          },
                        ),
                      ),
              locale: const Locale('pt', 'BR'),
              supportedLocales: const [Locale('pt', 'BR')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              routes: {'/market': (_) => const MarketScreen()},
              home: screen,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  void cleanup(WidgetTester tester) {
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets(
    'renders the remaining screens with synthetic data at standard and enlarged text',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      cleanup(tester);
      final db = database();
      await tester.runAsync(() async {
        await db
            .into(db.checkInTable)
            .insert(
              CheckInTableCompanion.insert(
                id: '2026-12-12',
                energy: 4,
                focus: 3,
                motivation: 5,
                createdAt: DateTime(2026, 12, 12, 15),
              ),
            );
        await db
            .into(db.checkInTable)
            .insert(
              CheckInTableCompanion.insert(
                id: '2026-12-13',
                energy: 3,
                focus: 4,
                motivation: 4,
                createdAt: today,
              ),
            );
        await db
            .into(db.taskTable)
            .insert(
              TaskTableCompanion.insert(
                id: 'open-task',
                title: 'Organizar o material',
                priority: 'low',
                date: today,
              ),
            );
        await db
            .into(db.taskTable)
            .insert(
              TaskTableCompanion.insert(
                id: 'done-task',
                title: 'Planejar o dia',
                priority: 'medium',
                date: today,
                isCompleted: const Value(true),
              ),
            );
        await db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                id: 'gym',
                title: 'Atividade física',
                completedDates: '["2026-12-09","2026-12-11","2026-12-13"]',
              ),
            );
        await db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                id: 'reading',
                title: 'Leitura',
                completedDates: '["2026-12-12"]',
              ),
            );
        final inbox = LocalNotificationInbox(db);
        await inbox.reconcileWithCommitments(today);
        final notices = await inbox.getLocalNotifications();
        if (notices.isNotEmpty) await inbox.markAsRead(notices.first);
      });

      for (final t in LifeTheme.values) {
        palette = t;
        for (final (name, screen) in <(String, Widget)>[
          ('home', Scaffold(body: HomeScreen(now: () => today))),
          ('plan', Scaffold(body: HomeScreen(now: () => today))),
          ('tasks', TasksScreen(onOpenFocus: () {})),
          ('habits', const HabitsScreen()),
          ('goals', const GoalsScreen()),
          ('study', const StudyScreen()),
          ('cards', const RevisarScreen()),
          ('focus', const FocusScreen()),
          ('finance', const FinanceScreen()),
          ('market', const MarketScreen()),
          ('health', const HealthScreen()),
          ('cycle', const LocalCycleScreen()),
          ('checkin', const CheckInScreen()),
          ('analytics', const LocalAnalyticsScreen()),
          ('inbox', const LocalNotificationCenterScreen()),
          ('profile', const LocalProfileScreen()),
          ('reminder', const LocalTaskReminderScreen()),
          ('privacy', const LocalPrivacyScreen()),
          ('catalog', const LocalModuleCatalog()),
        ]) {
          viewport(tester, const Size(412, 932));
          await mount(tester, db, screen);
          if (name == 'home') {
            expect(find.byType(DailyScorePanel), findsNothing);
            expect(find.text('Planejar meu dia'), findsOneWidget);
          }
          if (name == 'plan') {
            await tester.tap(find.text('Planejar meu dia'));
            await tester.pumpAndSettle();
          }
          if (name == 'analytics')
            expect(find.byType(DailyScorePanel), findsOneWidget);
          if (name == 'checkin') {
            await tester.tap(find.text('Histórico'));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: '$name ${t.id}');
          if (name == 'home' ||
              (t == LifeTheme.light &&
                  [
                    'finance',
                    'tasks',
                    'health',
                    'study',
                    'plan',
                  ].contains(name)) ||
              name ==
                  [
                    'profile',
                    'habits',
                    'focus',
                    'analytics',
                    'market',
                    'checkin',
                  ][t.index])
            await capture(tester, '${t.id}-$name');
          debugPrint('RENDER ${t.id} $name');
          await unmount(tester);
        }
      }
      palette = LifeTheme.original;
      viewport(tester, const Size(412, 932));
      await mount(tester, db, const ThemeStudio());
      await capture(tester, 'studio');
      Future<void> select(String label) async {
        final item = find.text(label);
        await tester.scrollUntilVisible(
          item,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Pré-visualizar'));
        await tester.pumpAndSettle();
      }

      await select('Pure Light');
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(ThemeStudio)).life, LifeTheme.light);
      await tester.ensureVisible(find.text('Pure Light'));
      await tester.pumpAndSettle();
      await capture(tester, 'applied');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await select('Aurora Borealis');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await capture(tester, 'locked');
      await tester.tap(find.text('Pré-visualizar'));
      await tester.pumpAndSettle();
      await capture(tester, 'preview');
      await tester.tap(find.text('Voltar à galeria'));
      await tester.pumpAndSettle();
      viewport(tester, const Size(320, 760), 2);
      await tester.pumpAndSettle();
      await capture(tester, 'large');
      await unmount(tester);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
