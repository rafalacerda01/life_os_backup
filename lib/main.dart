import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_storage_inspector.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'package:life_os/features/tasks/data/services/local_task_reminder.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:life_os/features/onboarding/presentation/cosmic_dawn_splash.dart';
import 'package:life_os/features/onboarding/presentation/official_entry_presentation.dart';

import 'main_local.dart'
    show LocalFirstDevelopmentApp, prepareLocalDeviceSession;

const _host = MethodChannel('lifeos.official_local_candidate');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    FutureBuilder<Widget>(
      future: _start(),
      builder: (_, snapshot) => OfficialEntryPresentation(
        nativeLifecycle: Platform.isAndroid,
        child: snapshot.data,
      ),
    ),
  );
}

Future<Widget> _start() async {
  LocalDeviceSession? session;
  try {
    if (!Platform.isAndroid) {
      throw StateError('OFFICIAL_LOCAL_ANDROID_HOST_REQUIRED');
    }
    final admission = await _host.invokeMapMethod<String, Object?>('admission');
    final epoch = admission?['epoch'];
    final uid = admission?['uid'];
    final namespace = admission?['namespace'];
    if (epoch is! int ||
        epoch < 1 ||
        (uid == null && namespace != null) ||
        (uid != null &&
            (uid is! String ||
                !LocalDatabaseIdentity.isValidLocalInstallationId(uid) ||
                LocalDatabaseIdentity(uid).namespace != namespace))) {
      throw StateError('OFFICIAL_LOCAL_ADMISSION_INVALID');
    }
    session = await prepareLocalDeviceSession(
      inspector: LocalInstallationStorageInspector(
        documentsDirectory: getApplicationDocumentsDirectory,
        supportDirectory: getApplicationSupportDirectory,
        allowOfficialStartupCoordinator: true,
        allowOfficialNotificationPermissionHistory: uid != null,
      ),
      expectedInstallationId: uid as String?,
    );
    final identity = session.requirePrepared().identity!;
    if (uid == null) {
      await LocalProfileSettingsStore(identity).initializeOnboarding();
    }
    if (!identical(
      await _host.invokeMethod<bool>('opened', {
        'uid': identity.uid,
        'namespace': identity.namespace,
      }),
      true,
    )) {
      throw StateError('OFFICIAL_LOCAL_ADMISSION_UNATTESTED');
    }
    return LocalFirstDevelopmentApp(
      session: session,
      startOnDashboard: true,
      taskReminder: const _NativeTaskReminder(),
      medicationReminder: _NativeMedicationReminder(identity.namespace, epoch),
    );
  } catch (_) {
    try {
      await session?.dispose();
    } catch (_) {
      // Cleanup failure never permits the dashboard to open.
    }
    debugPrint('LIFE_OS_DART_STARTUP_DENIED');
    return const _StartupMessage('Abertura local bloqueada.');
  }
}

class _NativeTaskReminder implements TaskReminder {
  const _NativeTaskReminder();

  @override
  Future<TaskReminderStatus> status() async {
    final status = await _host.invokeMapMethod<String, Object?>(
      'reminderStatus',
    );
    return (
      minuteOfDay: status!['minute'] as int?,
      needsRecovery: status['needsRecovery'] as bool,
    );
  }

  @override
  Future<bool> create(int minuteOfDay) async {
    if (!(await LocalSystemHandoff.run(
      () => Permission.notification.request(),
    )).isGranted)
      return false;
    return await _host.invokeMethod<bool>('createReminder', minuteOfDay) ==
        true;
  }

  @override
  Future<void> remove() => _host.invokeMethod<void>('cancelReminder');
}

class _NativeMedicationReminder implements MedicationReminder {
  const _NativeMedicationReminder(this.namespace, this.epoch);

  final String namespace;
  final int epoch;

  Map<String, Object> _arguments(String id) => {
    'id': id,
    'namespace': namespace,
    'epoch': epoch,
  };

  @override
  Future<MedicationReminderStatus> status(String id) async {
    final value = (await _host.invokeMapMethod<String, Object?>(
      'healthReminderStatus',
      _arguments(id),
    ))!;
    return (
      minuteOfDay: value['minute'] as int?,
      armed: value['armed'] as bool,
      allowed: value['allowed'] as bool,
      exact: value['exact'] as bool,
    );
  }

  @override
  Future<bool> requestPermission() async => (await LocalSystemHandoff.run(
    () => Permission.notification.request(),
  )).isGranted;

  @override
  Future<bool> schedule(String id, int minuteOfDay, DateTime? end) async =>
      await _host.invokeMethod<bool>('scheduleHealthReminder', {
        ..._arguments(id),
        'minute': minuteOfDay,
        'expires': end?.millisecondsSinceEpoch,
      }) ==
      true;

  @override
  Future<void> cancel(String id) =>
      _host.invokeMethod<void>('cancelHealthReminder', _arguments(id));
}

class _StartupMessage extends StatelessWidget {
  const _StartupMessage(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: Scaffold(
      backgroundColor: cosmicDawnBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/branding/life_os_mark.png',
                  width: 76,
                  height: 76,
                ),
                const SizedBox(height: 20),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  semanticsLabel: message,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
