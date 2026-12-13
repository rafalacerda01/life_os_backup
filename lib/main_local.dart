import 'package:life_os/core/theme/life_motion.dart';
import 'dart:async';
import 'core/theme/theme_preference.dart';
import 'features/settings/presentation/theme_studio.dart';

import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/features/premium/commercial/authority.dart';
import 'package:life_os/features/premium/commercial/checkout.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_identity_provider.dart';
import 'package:life_os/core/database/local_installation_storage_inspector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:life_os/core/db/user_db_key_manager.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/home/presentation/screens/home_screen.dart';
import 'package:life_os/features/home/presentation/screens/local_module.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_screen.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';
import 'package:life_os/features/settings/presentation/local_support_screen.dart';
import 'package:life_os/features/settings/presentation/local_navigation_settings_screen.dart';
import 'package:life_os/features/analytics/presentation/analytics_screen.dart';
import 'package:life_os/features/market/presentation/market_screen.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';
import 'package:life_os/features/notifications/presentation/screens/local_notification_center_screen.dart';
import 'package:life_os/features/tasks/data/services/local_task_reminder.dart';
import 'package:life_os/features/tasks/presentation/local_task_reminder_screen.dart';
import 'package:life_os/features/health/presentation/health_screen.dart';
import 'package:life_os/features/health/presentation/cycle/local_cycle_screen.dart';
import 'package:life_os/features/focus/presentation/providers/screens/focus_screen.dart';
import 'package:life_os/core/utils/app_logger.dart';
import 'package:life_os/features/tasks/presentation/tasks_screen.dart';
import 'package:life_os/features/finance/presentation/finance_screen.dart';
import 'package:life_os/features/habits/presentation/habits_screen.dart';
import 'package:life_os/features/goals/presentation/goals_screen.dart';
import 'package:life_os/features/checkin/presentation/checkin_screen.dart';
import 'package:life_os/features/study/presentation/study_screen.dart';

const localLabChannel = MethodChannel('lifeos.local_lab');

/// Entrypoint for the isolated Android development package.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(_start());
}

Future<LocalDeviceSession> prepareLocalDevelopmentSession() async {
  if (!Platform.isAndroid || kReleaseMode) {
    throw StateError('LOCAL_DEVELOPMENT_ANDROID_HOST_REQUIRED');
  }
  // Check the native host BEFORE any identity, key or database operation.
  final audit = await localLabChannel.invokeMapMethod<String, Object?>('audit');
  if (audit?['package'] != 'com.rafalacerda.lifeos.localdev' ||
      audit?['firebaseApps'] != 0 ||
      (audit?['forbiddenPluginsRegistered'] as List?)?.isEmpty != true) {
    throw StateError('LOCAL_DEVELOPMENT_ANDROID_HOST_REQUIRED');
  }
  return prepareLocalDeviceSession(
    inspector: LocalInstallationStorageInspector(
      documentsDirectory: getApplicationDocumentsDirectory,
      supportDirectory: getApplicationSupportDirectory,
      allowInstallationReminders: true,
      allowAndroidProfileVerifierCache: true,
    ),
  );
}

Future<LocalDeviceSession> prepareLocalDeviceSession({
  required LocalInstallationStorageInspector inspector,
  String? expectedInstallationId,
  PremiumAuthority? commercialAuthority,
}) async {
  await initializeDateFormatting('pt_BR');
  final container = ProviderContainer(
    overrides: [
      localInstallationStorageInspectorProvider.overrideWithValue(inspector),
      localExpectedInstallationIdProvider.overrideWithValue(
        expectedInstallationId,
      ),
    ],
  );
  final session = LocalDeviceSession(
    identityService: container.read(localInstallationIdentityServiceProvider),
    commercialAuthority: commercialAuthority,
    clearKeyCache: UserDbKeyManager.instance.clearCache,
  );
  try {
    await session.open();
    return session;
  } catch (_) {
    await session.dispose();
    rethrow;
  } finally {
    container.dispose();
  }
}

Future<void> _start() async {
  runApp(const _LocalMessageApp(loading: true));
  try {
    final session = await prepareLocalDevelopmentSession();
    runApp(LocalFirstDevelopmentApp(session: session));
  } catch (error, stack) {
    AppLogger.e(
      'Abertura local recusada; armazenamento preservado.',
      error,
      stack,
    );
    runApp(const _LocalMessageApp(loading: false));
  }
}

Widget _modulePage(BuildContext context, LocalModule module) =>
    switch (module) {
      LocalModule.home => const HomeScreen(),
      LocalModule.tasks => TasksScreen(
        onOpenFocus: () =>
            Navigator.of(context).pushNamed(LocalModule.focus.route),
      ),
      LocalModule.habits => const HabitsScreen(),
      LocalModule.goals => const GoalsScreen(),
      LocalModule.study => const StudyScreen(),
      LocalModule.focus => const FocusScreen(),
      LocalModule.finance => const FinanceScreen(),
      LocalModule.market => const MarketScreen(),
      LocalModule.health => const HealthScreen(),
      LocalModule.checkin => const CheckInScreen(),
    };

class LocalFirstDevelopmentApp extends StatefulWidget {
  const LocalFirstDevelopmentApp({
    required this.session,
    this.taskReminder,
    this.medicationReminder,
    this.startOnDashboard = false,
    this.commercialCheckout,
    super.key,
  });
  final TaskReminder? taskReminder;
  final MedicationReminder? medicationReminder;
  final bool startOnDashboard;
  final LocalDeviceSession session;
  final CommercialCheckout? commercialCheckout;
  @override
  State<LocalFirstDevelopmentApp> createState() =>
      _LocalFirstDevelopmentAppState();
}

class _LocalFirstDevelopmentAppState extends State<LocalFirstDevelopmentApp> {
  late final _reminderDatabase = widget.session.requirePrepared();
  AppLifecycleListener? _commercialLifecycle;

  @override
  void initState() {
    super.initState();
    final checkout = widget.commercialCheckout;
    if (checkout != null) {
      _commercialLifecycle = AppLifecycleListener(
        onResume: () => unawaited(checkout.resume()),
      );
      unawaited(checkout.initialize());
    }
  }

  late final _taskReminder = LocalTaskReminder(
    identity: _reminderDatabase.identity!,
    isCurrent: () {
      if (!mounted) return false;
      try {
        return identical(widget.session.requirePrepared(), _reminderDatabase);
      } catch (_) {
        return false;
      }
    },
  );

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(widget.session.requirePrepared()),
      appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
      localCommercialCheckoutProvider.overrideWithValue(
        widget.commercialCheckout,
      ),
      localMedicationReminderProvider.overrideWithValue(
        widget.medicationReminder,
      ),
      localTaskReminderProvider.overrideWithValue(
        widget.taskReminder ?? _taskReminder,
      ),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final active = ref.watch(themePreferenceProvider);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: active.overlay,
          child: MaterialApp(
            themeAnimationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : lifeTransitionDuration,
            routes: {
              '/profile/themes': (_) => const ThemeStudio(),
              for (final module in LocalModule.valuesForShortcuts)
                module.route: (context) => _modulePage(context, module),
              '/modules': (context) => const LocalModuleCatalog(),
              '/health/cycle': (context) => const LocalCycleScreen(),
              '/analytics': (context) => const AnalyticsScreen(),
              '/profile': (context) => const LocalProfileScreen(),
              '/profile/privacy': (context) => const LocalPrivacyScreen(),
              '/profile/navigation': (context) =>
                  const LocalNavigationSettingsScreen(),
              '/premium': (context) => Consumer(
                builder: (context, ref, _) => LocalPremiumScreen(
                  plan: ref.watch(planLimitsProvider),
                  checkout: ref.watch(localCommercialCheckoutProvider),
                ),
              ),
              '/support': (context) => const LocalSupportScreen(),
              '/notifications': (context) =>
                  const LocalNotificationCenterScreen(),
              '/profile/task-reminder': (context) =>
                  const LocalTaskReminderScreen(),
            },
            title: 'Life OS Local',
            builder: (context, child) => LocalProfileAppLock(child: child!),
            debugShowCheckedModeBanner: false,
            theme: active.build().copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: LifePageTransitions(),
                  TargetPlatform.windows: LifePageTransitions(),
                },
              ),
            ),
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LocalNavigationShell(
              page: _modulePage,
              startOnDashboard: widget.startOnDashboard,
            ),
          ),
        );
      },
    ),
  );

  @override
  void dispose() {
    _commercialLifecycle?.dispose();
    unawaited(widget.session.dispose());
    super.dispose();
  }
}

class _LocalMessageApp extends StatelessWidget {
  const _LocalMessageApp({required this.loading});
  final bool loading;
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: localAppTheme(),
    home: Scaffold(
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Não foi possível abrir o armazenamento local.'),
                    const SizedBox(height: 12),
                    const Text(
                      'Seus arquivos e chaves foram preservados. Uma instalação anterior pode precisar de migração verificada.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => unawaited(_start()),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
      ),
    ),
  );
}
