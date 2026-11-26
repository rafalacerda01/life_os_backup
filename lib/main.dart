import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_device_session.dart';
import 'package:life_os/core/database/local_installation_storage_inspector.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'package:life_os/features/tasks/data/services/local_task_reminder.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'main_local.dart'
    show LocalFirstDevelopmentApp, prepareLocalDeviceSession;

const _host = MethodChannel('lifeos.official_local_candidate');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _StartupMessage('Verificando armazenamento local…'));
  unawaited(_start());
}

Future<void> _start() async {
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
    if (!identical(
      await _host.invokeMethod<bool>('opened', {
        'uid': identity.uid,
        'namespace': identity.namespace,
      }),
      true,
    )) {
      throw StateError('OFFICIAL_LOCAL_ADMISSION_UNATTESTED');
    }
    runApp(
      LocalFirstDevelopmentApp(
        session: session,
        taskReminder: const _NativeTaskReminder(),
        medicationReminder: _NativeMedicationReminder(
          identity.namespace,
          epoch,
        ),
      ),
    );
  } catch (_) {
    try {
      await session?.dispose();
    } finally {
      debugPrint('LIFE_OS_DART_STARTUP_DENIED');
      runApp(const _StartupMessage('Abertura local bloqueada.'));
    }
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
    if (!(await Permission.notification.request()).isGranted) return false;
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
  Future<bool> requestPermission() async =>
      (await Permission.notification.request()).isGranted;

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
    home: Scaffold(body: Center(child: Text(message))),
  );
}
