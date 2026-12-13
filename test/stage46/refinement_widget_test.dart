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
  const evidence = String.fromEnvironment('STAGE46_EVIDENCE');
  const materialFonts = String.fromEnvironment('STAGE46_FONT_CACHE');
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    if (evidence.isEmpty) return;
    Future<ByteData> font(String name) async =>
        ByteData.sublistView(await File('$materialFonts/$name').readAsBytes());
    await (FontLoader('Stage46Roboto')
          ..addFont(font('roboto-regular.ttf'))
          ..addFont(font('roboto-medium.ttf'))
          ..addFont(font('roboto-bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(font('materialicons-regular.otf'))).load();
  });
  const surfaceKey = ValueKey('stage46-render');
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
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme:
                localAppTheme(
                  fontFamily: evidence.isEmpty ? null : 'Stage46Roboto',
                ).copyWith(
                  platform: TargetPlatform.android,
                  pageTransitionsTheme: const PageTransitionsTheme(
                    builders: {TargetPlatform.android: LifePageTransitions()},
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
    'fresh Market offers explicit first list and selects long names at 2x',
    (tester) async {
      cleanup(tester);
      final db = database();
      final market = MarketRepository(db);
      expect(await tester.runAsync(() => market.watchLists().first), isEmpty);
      viewport(tester, const Size(412, 900));
      await mount(tester, db, const MarketScreen());
      expect(find.text('Criar minha primeira lista'), findsOneWidget);
      await capture(tester, '07-mercado-sem-listas');
      await tester.tap(find.text('Criar minha primeira lista'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Compras de teste');
      await tester.tap(find.text('Criar lista'));
      await tester.pump(const Duration(milliseconds: 300));
      // The Drift query runs outside the widget test's fake clock.
      final created = await tester.runAsync(
        () => market
            .watchLists()
            .firstWhere((lists) => lists.isNotEmpty)
            .timeout(const Duration(seconds: 4)),
      );
      expect(created?.single.name, 'Compras de teste');
      await tester.pumpAndSettle();
      expect(find.text('Compras de teste'), findsOneWidget);

      const longName =
          'Lista sintética para o mercado, a farmácia e a feira do próximo fim de semana';
      await tester.runAsync(() => market.createList(longName));
      await tester.pumpAndSettle();
      viewport(tester, const Size(320, 760), 2);
      await tester.pumpAndSettle();
      final switcher = find.text('Trocar lista');
      if (switcher.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          switcher,
          180,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(switcher);
      await tester.pumpAndSettle();
      await tester.tap(switcher);
      await tester.pumpAndSettle();
      expect(find.text('Selecione uma lista'), findsOneWidget);
      expect(find.text(longName), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, '08-mercado-seletor-320-fonte-2x');
      await tester.tap(find.text(longName));
      await tester.pumpAndSettle();
      expect(find.text(longName), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    },
  );

  testWidgets(
    'renders the remaining screens with synthetic data at standard and enlarged text',
    (tester) async {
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

      for (final (name, screen) in <(String, Widget)>[
        ('01-check-in', const CheckInScreen()),
        ('03-perfil', const LocalProfileScreen()),
        ('04-lembretes', const LocalTaskReminderScreen()),
        ('05-habitos', const HabitsScreen()),
        ('06-analises', const LocalAnalyticsScreen()),
        ('09-home', HomeScreen(now: () => today)),
        ('10-central', const LocalNotificationCenterScreen()),
      ]) {
        viewport(tester, const Size(412, 932));
        await mount(
          tester,
          db,
          screen is HomeScreen ? Scaffold(body: screen) : screen,
        );
        expect(tester.takeException(), isNull, reason: name);
        if (screen is HomeScreen) {
          expect(find.byType(DailyScorePanel), findsNothing);
          expect(find.text('Planejar meu dia'), findsOneWidget);
        }
        await capture(tester, name);
        if (screen is CheckInScreen) {
          await tester.tap(find.text('Histórico'));
          await tester.pumpAndSettle();
          expect(find.textContaining('Energia 4'), findsOneWidget);
          await capture(tester, '02-historico');
        }
        viewport(tester, const Size(320, 760), 2);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$name at 320 and 2x');
        await unmount(tester);
      }
      viewport(tester, const Size(800, 960));
      await mount(tester, db, const LocalAnalyticsScreen());
      expect(tester.takeException(), isNull);
      await unmount(tester);
    },
  );

  testWidgets('named route fades and slides, then bypasses motion on request', (
    tester,
  ) async {
    cleanup(tester);
    final db = database();
    await mount(
      tester,
      db,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.pushNamed(context, '/market'),
            child: const Text('Abrir Mercado'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir Mercado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final entrance = find.ancestor(
      of: find.byType(MarketScreen, skipOffstage: false),
      matching: find.byType(LifeEntrance, skipOffstage: false),
    );
    expect(entrance, findsOneWidget);
    expect(tester.widget<LifeEntrance>(entrance).progress.value, lessThan(1));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Abrir Mercado'), findsOneWidget);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.tap(find.text('Abrir Mercado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(entrance, findsOneWidget);
    expect(
      find.descendant(of: entrance, matching: find.byType(SlideTransition)),
      findsNothing,
    );
    await tester.pumpAndSettle();
    await unmount(tester);
  });
}
