import 'dart:async';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_identity_provider.dart';
import 'package:life_os/core/database/local_installation_storage_inspector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:life_os/core/db/user_db_key_manager.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/home/presentation/screens/home_screen.dart';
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

ThemeData _theme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF070B14),
  useMaterial3: true,
);

class LocalFirstDevelopmentApp extends StatefulWidget {
  const LocalFirstDevelopmentApp({
    required this.session,
    this.taskReminder,
    this.medicationReminder,
    this.startOnDashboard = false,
    super.key,
  });
  final TaskReminder? taskReminder;
  final MedicationReminder? medicationReminder;
  final bool startOnDashboard;
  final LocalDeviceSession session;
  @override
  State<LocalFirstDevelopmentApp> createState() =>
      _LocalFirstDevelopmentAppState();
}

class _LocalFirstDevelopmentAppState extends State<LocalFirstDevelopmentApp> {
  late int _selectedModule = widget.startOnDashboard ? 7 : 0;
  late final _reminderDatabase = widget.session.requirePrepared();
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
      localMedicationReminderProvider.overrideWithValue(
        widget.medicationReminder,
      ),
      localTaskReminderProvider.overrideWithValue(
        widget.taskReminder ?? _taskReminder,
      ),
    ],
    child: MaterialApp(
      routes: {
        '/focus': (context) => const FocusScreen(),
        '/health/cycle': (context) => const LocalCycleScreen(),
        '/tasks': (context) => TasksScreen(
          onOpenFocus: () => Navigator.of(context).pushNamed('/focus'),
        ),
        '/habits': (context) => const HabitsScreen(),
        '/finance': (context) => const FinanceScreen(),
        '/study': (context) => const StudyScreen(),
        '/health': (context) => const HealthScreen(),
        '/analytics': (context) => const AnalyticsScreen(),
        '/market': (context) => const MarketScreen(),
        '/profile': (context) => const LocalProfileScreen(),
        '/notifications': (context) => const LocalNotificationCenterScreen(),
        '/profile/task-reminder': (context) => const LocalTaskReminderScreen(),
      },
      title: 'Life OS Local',
      builder: (context, child) => LocalProfileAppLock(child: child!),
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: switch (_selectedModule) {
          0 => Builder(
            builder: (context) => TasksScreen(
              onOpenFocus: () => Navigator.of(context).pushNamed('/focus'),
            ),
          ),
          1 => const FinanceScreen(),
          2 => const HabitsScreen(),
          3 => const GoalsScreen(),
          4 => const CheckInScreen(),
          5 => const StudyScreen(),
          6 => const HealthScreen(),
          _ => const HomeScreen(),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedModule,
          onDestinationSelected: (index) =>
              setState(() => _selectedModule = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.checklist_rounded),
              label: 'Tarefas',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'Finanças',
            ),
            NavigationDestination(
              icon: Icon(Icons.repeat_rounded),
              label: 'Hábitos',
            ),
            NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              label: 'Metas',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_rounded),
              label: 'Check-in',
            ),
            NavigationDestination(
              icon: Icon(Icons.school_outlined),
              label: 'Estudos',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              label: 'Saúde',
            ),
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Início',
            ),
          ],
        ),
      ),
    ),
  );

  @override
  void dispose() {
    unawaited(widget.session.dispose());
    super.dispose();
  }
}

class _LocalMessageApp extends StatelessWidget {
  const _LocalMessageApp({required this.loading});
  final bool loading;
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: _theme(),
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
