import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/dashboard/data/models/dashboard_model.dart';
import 'package:life_os/features/home/presentation/providers/home_provider.dart';
import 'package:life_os/features/home/presentation/screens/local_module.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_preferences.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_screen.dart';
import 'package:life_os/features/home/presentation/screens/orbital_assembly.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';
import 'package:life_os/features/onboarding/presentation/cosmic_dawn_splash.dart';
import 'package:life_os/features/onboarding/presentation/official_entry_presentation.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';

final day = NotifierProvider<_Day, int?>(_Day.new);

class _Day extends Notifier<int?> {
  @override
  int? build() => 76;
  void change(int? score) => state = score;
}

class _Shortcuts extends LocalNavigationController {
  @override
  Future<List<LocalModule>> build() async => LocalModule.defaults;

  void customize() => state = const AsyncData([LocalModule.finance]);
}

class _Profile extends LocalProfileSettingsController {
  _Profile(this.complete);

  final bool complete;

  @override
  Future<LocalProfileSettings> build() async => LocalProfileSettings(
    displayName: 'Perfil sintético',
    onboardingComplete: complete,
  );

  @override
  Future<bool> finishOnboarding(String name) async {
    state = AsyncData(LocalProfileSettings(displayName: name));
    return true;
  }

  void lock() => state = const AsyncData(
    LocalProfileSettings(
      displayName: 'Perfil sintético',
      requireDeviceUnlock: true,
    ),
  );
}

Widget orbitalFixture({
  bool directHome = true,
  bool onboardingComplete = true,
  bool reduce = false,
  double textScale = 1,
  GlobalKey<NavigatorState>? navigator,
}) => ProviderScope(
  overrides: [
    appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
    localProfileSettingsProvider.overrideWith(
      () => _Profile(onboardingComplete),
    ),
    localNavigationProvider.overrideWith(_Shortcuts.new),
    localUnreadNotificationsProvider.overrideWithValue(2),
    homeStateProvider.overrideWith((ref) {
      final score = ref.watch(day);
      return HomeStateData(
        dashboard: score == null
            ? null
            : DashboardModel(
                productivityScore: score.toDouble(),
                hasProductivityData: true,
                healthScore: score.toDouble(),
                hasHealthData: true,
                financialScore: score.toDouble(),
                hasFinancialData: true,
                studyStreak: 2,
                studyReviewQueue: 4,
                studyProgress: 60,
                activeMedications: 2,
                transactionsCount: 3,
                financeBalance: 245.56,
              ),
        completedHabitsToday: 3,
        totalHabits: 5,
        nextExam: null,
        medicationCount: 2,
        loadState: score == null ? HomeLoadState.loading : HomeLoadState.ready,
      );
    }),
  ],
  child: OfficialEntryPresentation(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: localAppTheme(fontFamily: 'Roboto'),
      navigatorKey: navigator,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduce,
          textScaler: TextScaler.linear(textScale),
        ),
        child: LocalProfileAppLock(child: child!),
      ),
      routes: {
        '/modules': (_) => const Scaffold(body: Text('Módulos autorizados')),
        '/notifications': (_) => const Scaffold(body: Text('Caixa de entrada')),
      },
      home: LocalNavigationShell(
        page: (_, module) => Center(child: Text('Página ${module.title}')),
        startOnDashboard: directHome,
      ),
    ),
  ),
);

const splashDuration = OfficialEntryPresentation.duration;

double? motion(WidgetTester tester) => tester
    .widgetList<OrbitalAssembly>(find.byType(OrbitalAssembly))
    .first
    .progress
    ?.value;

void lifecycle(WidgetTester tester, AppLifecycleState state) =>
    tester.binding.handleAppLifecycleStateChanged(state);

Future<void> reveal(WidgetTester tester) async {
  await tester.pump(splashDuration);
  await tester.pump();
}

Future<void> background(WidgetTester tester) async {
  lifecycle(tester, AppLifecycleState.inactive);
  lifecycle(tester, AppLifecycleState.hidden);
  lifecycle(tester, AppLifecycleState.paused);
  await tester.pump();
  lifecycle(tester, AppLifecycleState.resumed);
  await tester.pump();
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets(
    'Splash covers real Home, then controls work during the 2500ms animation',
    (tester) async {
      lifecycle(tester, AppLifecycleState.resumed);
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(orbitalFixture());
      await tester.pump(const Duration(milliseconds: 4999));
      expect(find.byType(CosmicDawnSplash), findsOneWidget);
      expect(find.bySemanticsLabel('Notificações'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.byType(CosmicDawnSplash), findsNothing);
      expect(motion(tester), 0);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('home-overall-score-value')))
            .data,
        '76%',
      );
      expect(find.bySemanticsLabel('Notificações'), findsOneWidget);
      semantics.dispose();
      await tester.pump(const Duration(milliseconds: 250));
      expect(motion(tester), closeTo(250 / 2500, 0.002));
      await tester.pump(const Duration(milliseconds: 2249));
      expect(motion(tester), lessThan(1));
      await tester.pump(const Duration(milliseconds: 1));
      expect(motion(tester), 1);
      await background(tester);
      await reveal(tester);
      expect(motion(tester), 0);
      await tester.tap(find.byTooltip('Notificações'));
      await tester.pumpAndSettle();
      expect(find.text('Caixa de entrada'), findsOneWidget);
    },
  );

  testWidgets('authorized non-Home tab or named route consumes the reveal', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.resumed);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      orbitalFixture(directHome: false, navigator: navigator),
    );
    await reveal(tester);
    expect(find.text('Página Tarefas'), findsOneWidget);
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(motion(tester), isNull);
    navigator.currentState!.pushNamed('/modules');
    await tester.pumpAndSettle();
    await background(tester);
    await reveal(tester);
    expect(find.text('Módulos autorizados'), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(motion(tester), isNull);
  });

  testWidgets('opening the drawer and navigating cancels without replay', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(orbitalFixture());
    await reveal(tester);
    await tester.pump(const Duration(milliseconds: 170));
    await tester.tap(find.byTooltip('Abrir menu'));
    await tester.pumpAndSettle();
    expect(motion(tester), isNull);
    await tester.tap(find.byTooltip('Fechar menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarefas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(motion(tester), isNull);
  });

  testWidgets('reduced motion presents real data immediately', (tester) async {
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(orbitalFixture(reduce: true));
    await reveal(tester);
    expect(motion(tester), isNull);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('home-overall-score-value')))
          .data,
      '76%',
    );
    expect(find.byTooltip('Abrir menu'), findsOneWidget);
  });

  testWidgets('first access animates only after the actual onboarding gate', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(orbitalFixture(onboardingComplete: false));
    await reveal(tester);
    expect(find.byType(OrbitalAssembly), findsNothing);
    expect(find.text('Boas-vindas ao Life OS'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Cadastro sintético');
    final open = find.text('Abrir o Life OS');
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pump();
    expect(motion(tester), 0);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('home-overall-score-value')))
          .data,
      '76%',
    );
  });

  testWidgets(
    'provider changes, real skeleton and changes in size retain the timeline',
    (tester) async {
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pumpWidget(orbitalFixture());
      await reveal(tester);
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(OrbitalAssembly).first),
      );
      await tester.pump(const Duration(milliseconds: 250));
      scope.read(day.notifier).change(null);
      await tester.pump();
      expect(find.text('0%'), findsNothing);
      expect(find.byType(OrbitalAssembly), findsNothing);
      await tester.pump(const Duration(milliseconds: 250));
      scope.read(day.notifier).change(89);
      (scope.read(localNavigationProvider.notifier) as _Shortcuts).customize();
      await tester.binding.setSurfaceSize(const Size(812, 412));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pump();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('home-overall-score-value')))
            .data,
        '89%',
      );
      expect(motion(tester), closeTo(500 / 2500, 0.002));
      await tester.pump(const Duration(milliseconds: 2000));
      expect(motion(tester), 1);
    },
  );

  testWidgets('lock hides Home and disposing during animation is clean', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(orbitalFixture());
    await reveal(tester);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(OrbitalAssembly).first),
    );
    (scope.read(localProfileSettingsProvider.notifier) as _Profile).lock();
    await tester.pump();
    expect(find.byType(OrbitalAssembly), findsNothing);
    expect(find.text('Life OS bloqueado'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
