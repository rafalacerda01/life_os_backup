import 'package:life_os/core/database/local_account_session.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'package:life_os/core/services/generational_read_policy.dart';
import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/core/services/notification_preferences.dart';
import 'package:life_os/core/services/notification_service.dart';
import 'package:life_os/core/services/sync_manager.dart';
import 'package:life_os/core/services/water_v2_controller.dart';
import 'package:life_os/core/services/legacy_water_queue.dart';
import 'package:life_os/core/utils/app_logger.dart';
import 'package:life_os/features/health/data/models/health_model.dart';
import 'package:life_os/features/health/services/medication_reminder_lifecycle.dart';

/// Registration remains unavailable until trusted Water V2 provisioning exists.
class WaterRegistrationUnavailable implements Exception {
  const WaterRegistrationUnavailable();

  @override
  String toString() => 'O registro de água está temporariamente indisponível.';
}

enum _PillStatusMutation { updated, unchanged }

class _HealthSessionChanged implements Exception {
  const _HealthSessionChanged();
}

class HealthRepository {
  final NotificationService? _remoteNotificationService;
  final FirebaseFirestore? _remoteFirestore;
  final FirebaseAuth? _remoteAuth;
  NotificationService get _notifService =>
      _remoteNotificationService ?? (throw const LocalRemoteSyncDisabled());
  FirebaseFirestore get _firestore =>
      _remoteFirestore ?? (throw const LocalRemoteSyncDisabled());
  FirebaseAuth get _auth =>
      _remoteAuth ?? (throw const LocalRemoteSyncDisabled());
  final AppDatabase _db;
  final LocalAccountLease? sessionLease;
  final bool medicationsOnly;
  final bool nativeRemindersEnabled;
  Future<void> _verifyRemoteRead(String uid) => GenerationalReadPolicy.verify(
    identity: _db.identity,
    lease: sessionLease,
    auth: _auth,
    store: _firestore,
    expectedUid: uid,
  );
  void _requireReadSession(String uid) => GenerationalReadPolicy.requireCurrent(
    identity: _db.identity,
    lease: sessionLease,
    auth: _auth,
    expectedUid: uid,
  );
  final SyncManager? _remoteSyncManager;
  SyncManager get _syncManager =>
      _remoteSyncManager ?? (throw const LocalRemoteSyncDisabled());
  final DateTime Function() _now;
  final Future<void> Function()? _beforeCycleSyncEnqueue;
  final MedicationReminderLifecycle? _medicationLifecycle;
  final MedicationReminder? _localReminder;

  final WaterV2Controller? _water;
  final Uuid _uuid = const Uuid();

  HealthRepository(
    NotificationService notifService,
    FirebaseFirestore firestore,
    FirebaseAuth auth,
    AppDatabase db,
    SyncManager syncManager, {
    LocalAccountLease? sessionLease,
    bool medicationsOnly = false,
    bool nativeRemindersEnabled = true,
    DateTime Function()? now,
    Future<void> Function()? beforeCycleSyncEnqueue,
    MedicationReminderLifecycle? medicationLifecycle,
    WaterV2Controller? waterController,
  }) : this._(
         notifService,
         firestore,
         auth,
         db,
         syncManager,
         now ?? DateTime.now,
         beforeCycleSyncEnqueue,
         medicationLifecycle ??
             MedicationReminderLifecycleService(db, notifService, now: now),
         waterController,
         sessionLease,
         medicationsOnly,
         nativeRemindersEnabled,
       );

  HealthRepository._(
    this._remoteNotificationService,
    this._remoteFirestore,
    this._remoteAuth,
    this._db,
    this._remoteSyncManager,
    this._now,
    this._beforeCycleSyncEnqueue,
    this._medicationLifecycle,
    this._water,
    this.sessionLease,
    this.medicationsOnly,
    this.nativeRemindersEnabled,
  ) : _localReminder = null;

  HealthRepository.local(
    this._db, {
    DateTime Function()? now,
    MedicationReminder? reminder,
  }) : _remoteNotificationService = null,
       _remoteFirestore = null,
       _remoteAuth = null,
       _remoteSyncManager = null,
       _now = now ?? DateTime.now,
       _beforeCycleSyncEnqueue = null,
       _medicationLifecycle = null,
       _localReminder = reminder,
       _water = null,
       sessionLease = null,
       medicationsOnly = false,
       nativeRemindersEnabled = false {
    if (!_db.isLocalOnly)
      throw ArgumentError('LOCAL_PROFILE_SYNC_POLICY_REQUIRED');
  }

  Future<void> _rebuildMedicationReminders(String userId) async {
    if (!nativeRemindersEnabled) return;
    if (!_isCurrentUser(userId)) return;
    try {
      await _medicationLifecycle!.rebuildMedicationReminders(
        shouldContinue: () => _isCurrentUser(userId),
      );
    } catch (_) {
      AppLogger.w('Falha ao reconciliar lembretes locais de medicamentos.');
    }
  }

  // ===========================================================================
  // CONSTANTES
  // ===========================================================================

  static const int _defaultCycleLengthDays = 28;
  static const int _defaultPeriodLengthDays = 5;
  static const int _maxWaterIntakeMl = 1000000;

  static const String _defaultMood = '—';

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  String _getTodayDocId() {
    return DateFormat('yyyy-MM-dd').format(_now());
  }

  String? _getUserId() {
    return _db.isLocalOnly ? _db.identity!.uid : _auth.currentUser?.uid;
  }

  bool _isCurrentUser(String expectedUid) => _getUserId() == expectedUid;

  void _requireCurrentUser(String expectedUid) {
    if (_db.isLocalOnly) {
      _db.localMutations.capture(expectedUid: expectedUid);
      return;
    }
    if (!_isCurrentUser(expectedUid)) {
      throw const _HealthSessionChanged();
    }
  }

  Map<String, dynamic>? _decodeCycleData(String? json) {
    if (json == null || json.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(json);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (e, stack) {
      AppLogger.e('Erro ao decodificar dados do ciclo menstrual.', e, stack);
    }

    return null;
  }

  String _encodeCycleData(Map<String, dynamic> cycleData) {
    return jsonEncode(cycleData);
  }

  Map<String, dynamic> _sanitizeCycleData(
    Map<String, dynamic> cycleData, {
    bool fallbackToCurrentDate = true,
  }) {
    final now = _now();

    final rawLastPeriodStart = cycleData['lastPeriodStart'];

    String? lastPeriodStart;

    if (rawLastPeriodStart is DateTime) {
      lastPeriodStart = rawLastPeriodStart.toIso8601String();
    } else if (rawLastPeriodStart is String &&
        rawLastPeriodStart.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawLastPeriodStart.trim());

      lastPeriodStart = parsed?.toIso8601String();
    }

    if (lastPeriodStart == null && fallbackToCurrentDate) {
      lastPeriodStart = now.toIso8601String();
    }

    final cycleLength = _normalizePositiveInt(
      cycleData['cycleLengthDays'],
      fallback: _defaultCycleLengthDays,
      min: 1,
      max: 120,
    );

    final periodLength = _normalizePositiveInt(
      cycleData['periodLengthDays'],
      fallback: _defaultPeriodLengthDays,
      min: 1,
      max: cycleLength,
    );

    final sanitized = <String, dynamic>{
      'isEnabled': cycleData['isEnabled'] == true,
      'cycleLengthDays': cycleLength,
      'periodLengthDays': periodLength,
    };

    if (lastPeriodStart != null) {
      sanitized['lastPeriodStart'] = lastPeriodStart;
    }

    return sanitized;
  }

  String? _validRemoteCycleDate(dynamic value) {
    if (value is! String) return null;

    final parsed = DateTime.tryParse(value.trim());
    return parsed?.toIso8601String();
  }

  static bool isCycleConfigurationValid(
    Map<String, dynamic>? cycleData, {
    DateTime? now,
  }) {
    if (cycleData == null) return false;

    final rawLastPeriodStart = cycleData['lastPeriodStart'];
    final lastPeriodStart = rawLastPeriodStart is DateTime
        ? rawLastPeriodStart
        : rawLastPeriodStart is String
        ? DateTime.tryParse(rawLastPeriodStart.trim())
        : null;
    if (lastPeriodStart == null) return false;

    final referenceDate = now ?? DateTime.now();
    final startDay = DateTime(
      lastPeriodStart.year,
      lastPeriodStart.month,
      lastPeriodStart.day,
    );
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    if (startDay.isAfter(today)) return false;

    final cycleLength = int.tryParse(
      cycleData['cycleLengthDays']?.toString() ?? '',
    );
    final periodLength = int.tryParse(
      cycleData['periodLengthDays']?.toString() ?? '',
    );

    return cycleLength != null &&
        cycleLength >= 1 &&
        cycleLength <= 120 &&
        periodLength != null &&
        periodLength >= 1 &&
        periodLength <= cycleLength;
  }

  Map<String, dynamic> _mergeRehydratedCycleData(
    Map<String, dynamic> remoteCycleData,
    Map<String, dynamic>? localCycleData,
  ) {
    final merged = <String, dynamic>{...?localCycleData, ...remoteCycleData};
    final remoteDate = _validRemoteCycleDate(
      remoteCycleData['lastPeriodStart'],
    );
    final localDate = _validRemoteCycleDate(localCycleData?['lastPeriodStart']);

    if (remoteDate != null) {
      merged['lastPeriodStart'] = remoteDate;
    } else if (localDate != null) {
      merged['lastPeriodStart'] = localDate;
    } else {
      merged.remove('lastPeriodStart');
    }

    return _sanitizeCycleData(merged, fallbackToCurrentDate: false);
  }

  int _normalizePositiveInt(
    dynamic value, {
    required int fallback,
    required int min,
    required int max,
  }) {
    final parsed = value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '');

    if (parsed == null) {
      return fallback.clamp(min, max);
    }

    return parsed.clamp(min, max);
  }

  DateTime? _timestampToDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  String _sanitizeMood(String value) {
    final cleanMood = InputSanitizer.sanitize(value.trim());

    if (cleanMood.isEmpty) {
      return _defaultMood;
    }

    return cleanMood;
  }

  Map<String, dynamic>? _validCycleData(String? json) {
    final cycleData = _decodeCycleData(json);

    if (cycleData == null || cycleData['isEnabled'] is! bool) {
      return null;
    }

    final cycleLength = int.tryParse(
      cycleData['cycleLengthDays']?.toString() ?? '',
    );
    final periodLength = int.tryParse(
      cycleData['periodLengthDays']?.toString() ?? '',
    );

    if (cycleLength == null ||
        cycleLength < 1 ||
        cycleLength > 120 ||
        periodLength == null ||
        periodLength < 1 ||
        periodLength > cycleLength) {
      return null;
    }

    return _sanitizeCycleData(cycleData, fallbackToCurrentDate: false);
  }

  Map<String, dynamic>? _latestCycleData(List<HealthEntry> entries) {
    Map<String, dynamic>? latestCycle;
    DateTime? latestDate;

    for (final entry in entries) {
      final cycle = _validCycleData(entry.menstrualCycleJson);

      if (cycle != null &&
          (latestDate == null || entry.date.isAfter(latestDate))) {
        latestCycle = cycle;
        latestDate = entry.date;
      }
    }

    return latestCycle;
  }

  Map<String, dynamic>? _latestStoredCycleData(List<HealthEntry> entries) {
    Map<String, dynamic>? latestCycle;
    DateTime? latestDate;

    for (final entry in entries) {
      final cycle = _decodeCycleData(entry.menstrualCycleJson);

      if (cycle != null &&
          cycle['isEnabled'] is bool &&
          (latestDate == null || entry.date.isAfter(latestDate))) {
        latestCycle = cycle;
        latestDate = entry.date;
      }
    }

    return latestCycle;
  }

  // ===========================================================================
  // 1. LEITURA — DRIFT / LOCAL FIRST
  // ===========================================================================

  Stream<HealthModel> getHealthStream() {
    return _db.select(_db.healthEntries).watch().map((entries) {
      final todayDocId = _getTodayDocId();
      HealthEntry? todayEntry;

      for (final entry in entries) {
        if (entry.docId == todayDocId) {
          todayEntry = entry;
          break;
        }
      }

      final todayCycle = _validCycleData(todayEntry?.menstrualCycleJson);
      final menstrualCycle = todayCycle ?? _latestCycleData(entries);

      if (todayEntry == null) {
        return HealthModel(
          mood: _defaultMood,
          waterIntakeMl: 0,
          hasTakenPillToday: false,
          menstrualCycle: menstrualCycle,
          date: _now(),
        );
      }

      return HealthModel(
        mood: todayEntry.mood,
        waterIntakeMl: todayEntry.waterIntakeMl.clamp(0, _maxWaterIntakeMl),
        hasTakenPillToday: todayEntry.hasTakenPillToday,
        menstrualCycle: menstrualCycle,
        date: todayEntry.date,
      );
    });
  }

  // ===========================================================================
  // 2. ESCRITA — OFFLINE FIRST
  // ===========================================================================

  Future<bool> updateCycleSettings(
    Map<String, dynamic> cycleData, {
    required String expectedUid,
  }) async {
    final ownerUid = expectedUid.trim();
    if (ownerUid.isEmpty || !_isCurrentUser(ownerUid)) return false;
    if (cycleData['isEnabled'] == true &&
        !isCycleConfigurationValid(cycleData, now: _now())) {
      return false;
    }

    final sanitizedCycleData = _sanitizeCycleData(cycleData);
    return _persistCycleSettings(sanitizedCycleData, ownerUid);
  }

  Future<bool> _persistCycleSettings(
    Map<String, dynamic> cycleData,
    String ownerUid,
  ) async {
    try {
      final todayDocId = _getTodayDocId();
      final now = _now();

      await _performCycleWrite(
        ownerUid,
        HealthEntriesCompanion(
          docId: Value(todayDocId),
          menstrualCycleJson: Value(_encodeCycleData(cycleData)),
          date: Value(now),
        ),
        <String, dynamic>{
          'menstrualCycle': cycleData,
          'date': now.toIso8601String(),
        },
      );
      return true;
    } on _HealthSessionChanged {
      return false;
    } catch (e, stack) {
      AppLogger.e('Erro ao atualizar ciclo menstrual.', e, stack);
      rethrow;
    }
  }

  String _validatedMedicationName(String name, int? durationDays) {
    final cleanName = InputSanitizer.sanitize(name);
    if (cleanName.isEmpty || cleanName.length > 200) {
      throw ArgumentError(
        'Informe um nome de medicamento com até 200 caracteres.',
      );
    }
    if (durationDays != null && (durationDays < 1 || durationDays > 3650)) {
      throw ArgumentError('Informe uma duração de 1 a 3650 dias.');
    }
    return cleanName;
  }

  /// Window changes require a new explicit reminder opt-in. A failed native
  /// cancellation prevents the database edit, and an interrupted edit is silent.
  Future<bool> editLocalMedication(
    int localId,
    String id, {
    required String name,
    required DateTime startDate,
    required int? durationDays,
  }) {
    if (!_db.isLocalOnly) throw const LocalRemoteSyncDisabled();
    final cleanName = _validatedMedicationName(name, durationDays);
    final ticket = _db.localMutations.capture(expectedUid: _db.identity!.uid);
    return _db.transaction(
      () async {
        final current =
            await (_db.select(_db.medications)..where(
                  (row) => row.id.equals(localId) & row.firestoreId.equals(id),
                ))
                .getSingleOrNull();
        if (current == null) throw StateError('Medicamento indisponível.');
        final windowChanged =
            current.startDate.millisecondsSinceEpoch ~/ 1000 !=
                startDate.millisecondsSinceEpoch ~/ 1000 ||
            current.durationDays != durationDays;
        final reminder = _localReminder;
        var canceled = false;
        if (windowChanged && reminder != null) {
          final status = await reminder.status(id);
          if (status.minuteOfDay != null) {
            await reminder.cancel(id);
            canceled = true;
          }
        }
        await (_db.update(
          _db.medications,
        )..where((row) => row.id.equals(localId))).write(
          MedicationsCompanion(
            name: Value(cleanName),
            startDate: windowChanged ? Value(startDate) : const Value.absent(),
            durationDays: windowChanged
                ? Value(durationDays)
                : const Value.absent(),
            endDate: windowChanged
                ? Value(
                    durationDays == null
                        ? null
                        : startDate.add(Duration(days: durationDays)),
                  )
                : const Value.absent(),
          ),
        );
        return canceled;
      },
      admission: ticket,
      waitForReopen: false,
    );
  }

  Future<void> addMedication(
    String name,
    DateTime startDate,
    int? durationDays,
  ) async {
    final userId = _getUserId();

    if (userId == null) {
      AppLogger.w(
        'Tentativa de adicionar medicamento sem usuário autenticado.',
      );
      return;
    }

    final cleanName = InputSanitizer.sanitize(name.trim());

    if (cleanName.isEmpty) {
      throw ArgumentError('O nome do medicamento não pode estar vazio.');
    }

    if (cleanName.length > 200) {
      throw ArgumentError('O nome do medicamento é muito longo.');
    }

    if (durationDays != null && durationDays <= 0) {
      throw ArgumentError('A duração do medicamento deve ser maior que zero.');
    }

    if (durationDays != null && durationDays > 3650) {
      throw ArgumentError(
        'A duração do medicamento não pode exceder 3650 dias.',
      );
    }

    try {
      final DateTime? endDate = durationDays != null
          ? startDate.add(Duration(days: durationDays))
          : null;

      final firestoreId = _uuid.v4();

      // =====================================================================
      // 1. DRIFT + SYNC QUEUE
      // =====================================================================

      await _db.transactionWithSync(
        ownerUid: userId,
        localOperation: () async {
          if (_db.isLocalOnly) {
            final count = _db.medications.id.count();
            final current =
                await (_db.selectOnly(_db.medications)..addColumns([count]))
                    .map((row) => row.read(count) ?? 0)
                    .getSingle();
            final limit = _db.localPlan.medications;
            if (!const QuotaService().canCreate(
              limit: limit,
              currentCount: current,
            )) {
              throw PlanQuotaExceeded(QuotaResource.medications, limit.maximum);
            }
          }
          await _db
              .into(_db.medications)
              .insert(
                MedicationsCompanion.insert(
                  firestoreId: firestoreId,
                  name: cleanName,
                  startDate: startDate,
                  durationDays: Value(durationDays),
                  endDate: Value(endDate),
                ),
              );
        },
        collection: 'medications',
        docId: firestoreId,
        operationType: 'create',
        payloadJson: jsonEncode({
          'name': cleanName,
          'startDate': startDate.toIso8601String(),
          'durationDays': durationDays,
          'endDate': endDate?.toIso8601String(),
        }),
      );

      _schedulePendingHealthSync();

      AppLogger.i('Medicamento salvo localmente com sucesso.');
      if (!nativeRemindersEnabled) return;

      // =====================================================================
      // 2. NOTIFICAÇÃO LOCAL
      // =====================================================================
      //
      // Continua fora da transação crítica.
      // Uma falha na notificação não desfaz o medicamento.
      //

      try {
        if (!_isCurrentUser(userId)) return;
        if (!isMedicationReminderEligible(
          startDate: startDate,
          endDate: endDate,
          durationDays: durationDays,
          now: _now(),
        )) {
          await _rebuildMedicationReminders(userId);
          return;
        }
        final permissionGranted = await _notifService.requestPermissions(
          preferenceKey: NotificationPreferenceKeys.medicationReminders,
        );

        if (!_isCurrentUser(userId)) return;
        if (!permissionGranted) {
          AppLogger.w(
            'Permissão de notificações não concedida. '
            'Medicamento permanece salvo sem lembrete.',
          );
          return;
        }

        await _notifService.requestExactAlarmPermission();
        if (!_isCurrentUser(userId)) return;
        if (!isMedicationReminderEligible(
          startDate: startDate,
          endDate: endDate,
          durationDays: durationDays,
          now: _now(),
        )) {
          await _rebuildMedicationReminders(userId);
          return;
        }

        await _rebuildMedicationReminders(userId);
      } catch (_) {
        AppLogger.w('Medicamento salvo sem lembrete local agendado.');
      }
    } catch (e, stack) {
      AppLogger.e('Erro ao adicionar medicamento.', e, stack);
      rethrow;
    }
  }

  Future<bool> scheduleLocalMedicationReminder(
    String id,
    int minuteOfDay,
  ) async {
    final reminder =
        _localReminder ??
        (throw StateError('LOCAL_MEDICATION_REMINDER_UNAVAILABLE'));
    if (minuteOfDay < 0 || minuteOfDay > 1439)
      throw ArgumentError.value(minuteOfDay);
    final ticket = _db.localMutations.capture(expectedUid: _db.identity!.uid);
    if (!await reminder.requestPermission()) return false;
    return _db.localMutations.run(
      () => _db.transaction(() async {
        final medication = await (_db.select(
          _db.medications,
        )..where((row) => row.firestoreId.equals(id))).getSingleOrNull();
        final now = _now();
        if (medication == null ||
            medication.startDate.isAfter(now) ||
            medication.endDate?.isAfter(now) == false) {
          throw StateError('LOCAL_MEDICATION_NOT_ACTIVE');
        }
        _db.localMutations.validateCurrentLease();
        return reminder.schedule(id, minuteOfDay, medication.endDate);
      }),
      ticket: ticket,
      waitForReopen: false,
    );
  }

  Future<void> deleteMedication(String docId, int localId) async {
    final userId = _getUserId();

    if (userId == null) {
      AppLogger.w('Tentativa de excluir medicamento sem usuário autenticado.');
      return;
    }

    final cleanDocId = docId.trim();

    Future<void> deleteLocalMedication() async {
      final deleted =
          await (_db.delete(_db.medications)..where((table) {
                final id = table.id.equals(localId);
                return _db.isLocalOnly
                    ? id & table.firestoreId.equals(cleanDocId)
                    : id;
              }))
              .go();
      if (_db.isLocalOnly) {
        if (deleted == 0) return;
        // A failed cancellation must roll back deletion to avoid an orphaned alarm.
        await _localReminder?.cancel(cleanDocId);
      }

      await (_db.delete(
        _db.notificationsTable,
      )..where((table) => table.id.equals('health_med_$cleanDocId'))).go();
    }

    try {
      // Registros realmente sincronizáveis entram
      // atomicamente na SyncQueue.
      if (cleanDocId.isNotEmpty && cleanDocId != 'pending') {
        await _db.transactionWithSync(
          ownerUid: userId,
          localOperation: deleteLocalMedication,
          collection: 'medications',
          docId: cleanDocId,
          operationType: 'delete',
          payloadJson: jsonEncode({'medicationId': cleanDocId}),
        );

        _schedulePendingHealthSync();
      } else {
        // Preserva o comportamento para registros
        // puramente locais / pendentes.
        await _db.transaction(deleteLocalMedication);
      }

      try {
        await _rebuildMedicationReminders(userId);
      } catch (_) {
        AppLogger.w('Medicamento removido sem reconciliação dos lembretes.');
      }
    } catch (e, stack) {
      AppLogger.e('Erro ao excluir medicamento.', e, stack);
      rethrow;
    }
  }

  // ===========================================================================
  // 3. ATUALIZAÇÃO DE SAÚDE DIÁRIA
  // ===========================================================================

  Future _performDualWrite(
    HealthEntriesCompanion companion,
    Map<String, dynamic> firestoreData,
  ) async {
    final userId = _getUserId();

    if (userId == null) {
      AppLogger.w('Tentativa de atualizar saúde sem usuário autenticado.');
      return;
    }

    try {
      final todayDocId = _getTodayDocId();
      final now = companion.date.present ? companion.date.value : _now();

      await _db.transactionWithSync(
        ownerUid: userId,
        localOperation: () async {
          await _upsertHealthEntry(
            docId: todayDocId,
            mood: companion.mood.present ? companion.mood.value : null,
            hasTakenPillToday: companion.hasTakenPillToday.present
                ? companion.hasTakenPillToday.value
                : null,
            menstrualCycleJson: companion.menstrualCycleJson.present
                ? companion.menstrualCycleJson.value
                : null,
            date: now,
          );
        },
        collection: 'health_info',
        docId: todayDocId,
        operationType: 'update',
        payloadJson: jsonEncode(firestoreData),
      );

      _schedulePendingHealthSync();
    } catch (e, stack) {
      AppLogger.e('Erro ao atualizar métrica de saúde local.', e, stack);
      rethrow;
    }
  }

  Future<void> _performCycleWrite(
    String expectedUid,
    HealthEntriesCompanion companion,
    Map<String, dynamic> syncData,
  ) async {
    _requireCurrentUser(expectedUid);
    final todayDocId = _getTodayDocId();
    final now = companion.date.present ? companion.date.value : _now();

    await _db.transaction(() async {
      _requireCurrentUser(expectedUid);
      await _upsertHealthEntry(
        docId: todayDocId,
        menstrualCycleJson: companion.menstrualCycleJson.value,
        date: now,
      );

      if (_db.isLocalOnly) return;
      await _beforeCycleSyncEnqueue?.call();
      _requireCurrentUser(expectedUid);
      await _db.insertSyncItem(
        ownerUid: expectedUid,
        collection: 'health_info',
        docId: todayDocId,
        operationType: 'update',
        payloadJson: jsonEncode(syncData),
      );
      _requireCurrentUser(expectedUid);
    });

    _schedulePendingHealthSync();
  }

  void _schedulePendingHealthSync() {
    if (_db.isLocalOnly) return;
    unawaited(
      _syncManager.processPendingItems().catchError((error, stackTrace) {
        AppLogger.e(
          'Erro ao processar fila de sincronização da saúde.',
          error,
          stackTrace,
        );
        return false;
      }),
    );
  }

  Future _upsertHealthEntry({
    required String docId,
    String? mood,
    bool? hasTakenPillToday,
    String? menstrualCycleJson,
    DateTime? date,
  }) async {
    final existing = await (_db.select(
      _db.healthEntries,
    )..where((table) => table.docId.equals(docId))).getSingleOrNull();

    final insertDate = date ?? DateTime.tryParse(docId) ?? _now();

    if (existing == null) {
      await _db
          .into(_db.healthEntries)
          .insert(
            HealthEntriesCompanion.insert(
              docId: docId,
              mood: Value(mood ?? _defaultMood),
              hasTakenPillToday: Value(hasTakenPillToday ?? false),
              menstrualCycleJson: Value(menstrualCycleJson),
              date: insertDate,
            ),
          );
    }

    final updates = HealthEntriesCompanion(
      mood: mood == null ? const Value.absent() : Value(mood),
      hasTakenPillToday: hasTakenPillToday == null
          ? const Value.absent()
          : Value(hasTakenPillToday),
      menstrualCycleJson: menstrualCycleJson == null
          ? const Value.absent()
          : Value(menstrualCycleJson),
      date: date == null ? const Value.absent() : Value(date),
    );

    await (_db.update(
      _db.healthEntries,
    )..where((table) => table.docId.equals(docId))).write(updates);
  }

  Stream<List<({String day, String? mood, String? symptoms})>>
  watchLocalObservations() {
    if (!_db.isLocalOnly) throw const LocalRemoteSyncDisabled();
    final entries = _db.healthEntries;
    final symptoms = _db.healthSymptoms;
    final query =
        _db.select(entries).join([
            leftOuterJoin(symptoms, symptoms.day.equalsExp(entries.docId)),
          ])
          ..where(
            entries.mood.equals(_defaultMood).not() | symptoms.day.isNotNull(),
          )
          ..orderBy([OrderingTerm.desc(entries.docId)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            day: row.readTable(entries).docId,
            mood: row.readTable(entries).mood == _defaultMood
                ? null
                : row.readTable(entries).mood,
            symptoms: row.readTableOrNull(symptoms)?.symptoms,
          ),
      ],
    );
  }

  Future<void> saveLocalObservation({
    required String day,
    required String? symptoms,
    String? mood,
    bool updateMood = false,
  }) {
    if (!_db.isLocalOnly) throw const LocalRemoteSyncDisabled();
    final dayDate = DateTime.tryParse(day);
    if (dayDate == null ||
        DateFormat('yyyy-MM-dd').format(dayDate) != day ||
        day.compareTo(_getTodayDocId()) > 0) {
      throw ArgumentError('Data inválida.');
    }
    final cleanSymptoms = InputSanitizer.sanitize(symptoms);
    final cleanMood = mood == null ? _defaultMood : _sanitizeMood(mood);
    if (cleanSymptoms.length > 500 || cleanMood.length > 40) {
      throw ArgumentError('Descreva os sintomas em até 500 caracteres.');
    }
    final ticket = _db.localMutations.capture(expectedUid: _db.identity!.uid);
    return _db.transaction(
      () async {
        final entries = _db.healthEntries;
        final row = await (_db.select(
          entries,
        )..where((entry) => entry.docId.equals(day))).getSingleOrNull();
        if (row == null &&
            (cleanSymptoms.isNotEmpty ||
                (updateMood && cleanMood != _defaultMood))) {
          if (day != _getTodayDocId())
            throw StateError('Registro indisponível.');
          await _db
              .into(entries)
              .insert(
                HealthEntriesCompanion.insert(
                  docId: day,
                  date: _now(),
                  mood: updateMood ? Value(cleanMood) : const Value.absent(),
                ),
              );
        } else if (row != null && updateMood) {
          await (_db.update(entries)..where((entry) => entry.docId.equals(day)))
              .write(HealthEntriesCompanion(mood: Value(cleanMood)));
        }
        if (cleanSymptoms.isEmpty) {
          await (_db.delete(
            _db.healthSymptoms,
          )..where((entry) => entry.day.equals(day))).go();
        } else {
          await _db
              .into(_db.healthSymptoms)
              .insertOnConflictUpdate(
                HealthSymptomsCompanion.insert(
                  day: day,
                  symptoms: cleanSymptoms,
                ),
              );
        }
      },
      admission: ticket,
      waitForReopen: false,
    );
  }

  Future updateMood(String newMood) async {
    final cleanMood = _sanitizeMood(newMood);

    if (cleanMood == _defaultMood && newMood.trim().isEmpty) {
      throw ArgumentError('O humor não pode estar vazio.');
    }

    final now = _now();

    // 🛡️ CORREÇÃO APLICADA AQUI (Envolvendo com Value(...))
    await _performDualWrite(
      HealthEntriesCompanion(
        docId: Value(_getTodayDocId()),
        mood: Value(cleanMood),
        date: Value(now),
      ),
      <String, dynamic>{'mood': cleanMood, 'date': now.toIso8601String()},
    );
  }

  Future<void> addWater() async {
    if (_db.isLocalOnly) {
      final owner = _db.identity!.uid;
      final now = _now();
      final day = DateFormat('yyyy-MM-dd').format(now);
      await _db.transaction(() async {
        final entry = await (_db.select(
          _db.healthEntries,
        )..where((table) => table.docId.equals(day))).getSingleOrNull();
        final current = entry?.waterIntakeMl ?? 0;
        const glassMl = 250;
        if (current < 0 || current > _maxWaterIntakeMl - glassMl) {
          throw const WaterRegistrationUnavailable();
        }
        if (entry == null) {
          await _db
              .into(_db.healthEntries)
              .insert(
                HealthEntriesCompanion.insert(
                  docId: day,
                  date: now,
                  waterIntakeMl: const Value(glassMl),
                ),
              );
        } else {
          await (_db.update(
            _db.healthEntries,
          )..where((table) => table.docId.equals(day))).write(
            HealthEntriesCompanion(waterIntakeMl: Value(current + glassMl)),
          );
        }
      }, admission: _db.localMutations.capture(expectedUid: owner));
      return;
    }
    // Remote accounts still require their trusted Water V2 admission.
    final water = _water;
    if (water == null || !water.isEnabled)
      throw const WaterRegistrationUnavailable();
    await water.addWater();
  }

  SimpleSelectStatement<$WaterV2PreferencesTable, WaterV2Preference>
  _localWaterPreference() {
    if (!_db.isLocalOnly)
      throw StateError('LOCAL_PROFILE_SYNC_POLICY_REQUIRED');
    final owner = _db.identity!.uid;
    return _db.select(_db.waterV2Preferences)
      ..where((table) => table.ownerUid.equals(owner));
  }

  int _readLocalGoal(WaterV2Preference? preference) {
    if (preference == null) return 3000;
    if (preference.epoch != null ||
        preference.initialHealthDay != null ||
        preference.revision != 0) {
      throw StateError('LOCAL_HYDRATION_PREFERENCE_CONFLICT');
    }
    return preference.goalMl;
  }

  Stream<int> watchLocalWaterGoal() =>
      _localWaterPreference().watchSingleOrNull().map(_readLocalGoal);

  Future<void> setLocalWaterGoal(int goalMl) async {
    final preference = _localWaterPreference();
    if (goalMl < 250 || goalMl > 10000 || goalMl % 250 != 0) {
      throw ArgumentError('INVALID_LOCAL_HYDRATION_GOAL');
    }
    final owner = _db.identity!.uid;
    await _db.transaction(() async {
      _readLocalGoal(await preference.getSingleOrNull());
      await _db
          .into(_db.waterV2Preferences)
          .insertOnConflictUpdate(
            WaterV2PreferencesCompanion.insert(
              ownerUid: owner,
              goalMl: Value(goalMl),
            ),
          );
    }, admission: _db.localMutations.capture(expectedUid: owner));
  }

  Future<bool?> getPillStatusForToday({required String expectedUid}) async {
    final normalizedExpectedUid = expectedUid.trim();
    if (normalizedExpectedUid.isEmpty ||
        !_isCurrentUser(normalizedExpectedUid)) {
      return null;
    }

    final todayDocId = _getTodayDocId();
    final existing = await (_db.select(
      _db.healthEntries,
    )..where((table) => table.docId.equals(todayDocId))).getSingleOrNull();

    if (!_isCurrentUser(normalizedExpectedUid)) return null;
    return existing?.hasTakenPillToday ?? false;
  }

  Future<bool> updatePillStatus(
    bool taken, {
    required String expectedUid,
  }) async {
    final currentUid = _getUserId();
    final normalizedExpectedUid = expectedUid.trim();
    if (currentUid == null ||
        normalizedExpectedUid.isEmpty ||
        normalizedExpectedUid != currentUid) {
      return false;
    }

    final ownerUid = normalizedExpectedUid;
    final todayDocId = _getTodayDocId();
    final now = _now();

    try {
      final mutation = await _db.transaction<_PillStatusMutation>(() async {
        _requireCurrentUser(ownerUid);
        final existing = await (_db.select(
          _db.healthEntries,
        )..where((table) => table.docId.equals(todayDocId))).getSingleOrNull();
        _requireCurrentUser(ownerUid);

        if ((existing?.hasTakenPillToday ?? false) == taken) {
          return _PillStatusMutation.unchanged;
        }

        await _upsertHealthEntry(
          docId: todayDocId,
          hasTakenPillToday: taken,
          date: now,
        );

        if (_db.isLocalOnly) return _PillStatusMutation.updated;
        await _beforeCycleSyncEnqueue?.call();
        _requireCurrentUser(ownerUid);

        await _db.insertSyncItem(
          ownerUid: ownerUid,
          collection: 'health_info',
          docId: todayDocId,
          operationType: 'update',
          payloadJson: jsonEncode(<String, dynamic>{
            'hasTakenPillToday': taken,
            'date': now.toIso8601String(),
          }),
        );
        _requireCurrentUser(ownerUid);
        return _PillStatusMutation.updated;
      });

      if (mutation == _PillStatusMutation.updated) {
        _schedulePendingHealthSync();
      }
      return true;
    } on _HealthSessionChanged {
      return false;
    }
  }

  Future<bool> toggleMenstrualCycleFeature(
    bool enable, {
    required String expectedUid,
  }) async {
    final ownerUid = expectedUid.trim();
    if (ownerUid.isEmpty || !_isCurrentUser(ownerUid)) return false;

    if (_db.isLocalOnly) {
      final admission = _db.localMutations.capture(expectedUid: ownerUid);
      return _db.transactionWithCommitGuard(
        () => _toggleCycleForOwner(enable, ownerUid),
        admission: admission,
        validateBeforeCommit: () => _requireCurrentUser(ownerUid),
      );
    }
    return _toggleCycleForOwner(enable, ownerUid);
  }

  Future<bool> _toggleCycleForOwner(bool enable, String ownerUid) async {
    final entries = await _db.select(_db.healthEntries).get();
    if (!_isCurrentUser(ownerUid)) return false;
    final cycleData = enable
        ? _latestCycleData(entries)
        : _latestStoredCycleData(entries);
    if (cycleData == null) return false;

    if (enable && !isCycleConfigurationValid(cycleData, now: _now())) {
      return false;
    }

    cycleData['isEnabled'] = enable;

    return enable
        ? updateCycleSettings(cycleData, expectedUid: ownerUid)
        : _persistCycleSettings(cycleData, ownerUid);
  }

  // ===========================================================================
  // 4. FIREBASE → DRIFT
  // ===========================================================================

  Future syncHealthFromFirebase() async {
    if (_db.isLocalOnly) return;
    final userId = _getUserId();

    if (userId == null || userId.trim().isEmpty) {
      AppLogger.w('SYNC Saúde ignorado: usuário não autenticado.');
      return;
    }

    try {
      AppLogger.i('SYNC Saúde: Iniciando...');
      final ticket = _db.localMutations.capture(expectedUid: userId);
      await _verifyRemoteRead(userId);
      final pullStartedAt = DateTime.now().millisecondsSinceEpoch;
      final pendingAtPullStart =
          await (_db.select(_db.syncQueueTable)..where(
                (item) =>
                    item.ownerUid.equals(userId) &
                    item.collection.equals('medications') &
                    item.status.equals(SyncQueuePersistenceStatus.pending),
              ))
              .get();
      _requireCurrentUser(userId);
      final pendingOperationIds = pendingAtPullStart
          .map((item) => item.id)
          .toList();
      final medsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .get(const GetOptions(source: Source.server));
      _requireCurrentUser(userId);
      await _verifyRemoteRead(userId);
      if (_db.identity?.generation != null &&
          !GenerationalReadPolicy.accepts(
            _db.identity,
            fromCache: medsSnapshot.metadata.isFromCache,
            pendingWrites: medsSnapshot.metadata.hasPendingWrites,
          ))
        throw StateError('GENERATIONAL_SNAPSHOT_UNCONFIRMED');
      final remoteMedicationIds = medsSnapshot.docs
          .map((doc) => doc.id)
          .toSet();
      await _db.transactionWithCommitGuard(
        admission: ticket,
        waitForReopen: false,
        validateBeforeCommit: () => _requireReadSession(userId),
        () async {
          _requireCurrentUser(userId);
          final authoritativeItems =
              await (_db.select(_db.syncQueueTable)..where(
                    (item) =>
                        item.ownerUid.equals(userId) &
                        item.collection.equals('medications') &
                        (item.status.equals(
                              SyncQueuePersistenceStatus.pending,
                            ) |
                            (item.status.equals(
                                  SyncQueuePersistenceStatus.succeeded,
                                ) &
                                (item.createdAt.isBiggerOrEqualValue(
                                      pullStartedAt,
                                    ) |
                                    item.id.isIn(pendingOperationIds)))),
                  ))
                  .get();
          final protectedMedicationIds = authoritativeItems
              .map((item) => item.docId)
              .toSet();
          _requireCurrentUser(userId);

          for (final doc in medsSnapshot.docs) {
            _requireCurrentUser(userId);
            if (protectedMedicationIds.contains(doc.id)) continue;
            await _syncMedicationDocument(doc: doc, expectedUid: userId);
          }

          final localMedications = await _db.select(_db.medications).get();
          _requireCurrentUser(userId);
          for (final medication in localMedications) {
            _requireCurrentUser(userId);
            final id = medication.firestoreId.trim();
            if (id.isEmpty ||
                id == 'pending' ||
                id == 'synced' ||
                remoteMedicationIds.contains(medication.firestoreId) ||
                protectedMedicationIds.contains(medication.firestoreId)) {
              continue;
            }
            await (_db.delete(
              _db.medications,
            )..where((table) => table.id.equals(medication.id))).go();
            _requireCurrentUser(userId);
          }
        },
      );

      await _rebuildMedicationReminders(userId);
      if (medicationsOnly) return;

      _requireCurrentUser(userId);
      final healthPullStartedAt = DateTime.now().millisecondsSinceEpoch;
      final pendingHealthAtPullStart =
          await (_db.select(_db.syncQueueTable)..where(
                (item) =>
                    item.ownerUid.equals(userId) &
                    item.collection.equals('health_info') &
                    item.status.equals(SyncQueuePersistenceStatus.pending),
              ))
              .get();
      _requireCurrentUser(userId);
      final pendingHealthOperationIds = pendingHealthAtPullStart
          .map((item) => item.id)
          .toList();
      final healthSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('health_info')
          .get(const GetOptions(source: Source.server));

      await _db.transaction(admission: ticket, waitForReopen: false, () async {
        _requireCurrentUser(userId);
        final authoritativeHealthItems =
            await (_db.select(_db.syncQueueTable)..where(
                  (item) =>
                      item.ownerUid.equals(userId) &
                      item.collection.equals('health_info') &
                      (item.status.equals(SyncQueuePersistenceStatus.pending) |
                          (item.status.equals(
                                SyncQueuePersistenceStatus.succeeded,
                              ) &
                              (item.createdAt.isBiggerOrEqualValue(
                                    healthPullStartedAt,
                                  ) |
                                  item.id.isIn(pendingHealthOperationIds)))),
                ))
                .get();
        _requireCurrentUser(userId);
        final protectedHealthDocIds = authoritativeHealthItems
            .where((item) => !LegacyWaterQueue.isWaterOnly(item))
            .map((item) => item.docId)
            .toSet();

        for (final doc in healthSnapshot.docs) {
          _requireCurrentUser(userId);
          if (protectedHealthDocIds.contains(doc.id)) continue;
          try {
            await _syncHealthDocument(doc: doc);
          } catch (e, stack) {
            AppLogger.e(
              'Erro ao sincronizar registro '
              'de saúde.',
              e,
              stack,
            );
          }
          _requireCurrentUser(userId);
        }
        _requireCurrentUser(userId);
      });

      AppLogger.i('SYNC Saúde: Concluído.');
    } on _HealthSessionChanged {
      return;
    } catch (e, stack) {
      AppLogger.e('SYNC Saúde: ERRO CRÍTICO.', e, stack);
    }
  }

  Future<
    ({
      String id,
      String name,
      DateTime startDate,
      DateTime? endDate,
      int? durationDays,
    })?
  >
  _syncMedicationDocument({
    required QueryDocumentSnapshot<Map<String, dynamic>> doc,
    required String expectedUid,
  }) async {
    final data = doc.data();

    final name = InputSanitizer.sanitize(data['name']?.toString() ?? '').trim();

    if (name.isEmpty) {
      AppLogger.w('Medicamento remoto ignorado: nome inválido.');
      return null;
    }

    final startDate = _timestampToDate(data['startDate']);

    if (startDate == null) {
      AppLogger.w('Medicamento remoto ignorado: data de início inválida.');
      return null;
    }

    int? durationDays;

    if (data['durationDays'] != null) {
      final parsed = data['durationDays'] is num
          ? (data['durationDays'] as num).toInt()
          : int.tryParse(data['durationDays'].toString());

      if (parsed != null && parsed > 0 && parsed <= 3650) {
        durationDays = parsed;
      }
    }

    final endDate = _timestampToDate(data['endDate']);

    final existing = await (_db.select(
      _db.medications,
    )..where((table) => table.firestoreId.equals(doc.id))).getSingleOrNull();
    _requireCurrentUser(expectedUid);

    if (existing != null) {
      return null;
    }

    await _db
        .into(_db.medications)
        .insert(
          MedicationsCompanion.insert(
            firestoreId: doc.id,
            name: name,
            startDate: startDate,
            durationDays: Value(durationDays),
            endDate: Value(endDate),
          ),
        );
    _requireCurrentUser(expectedUid);
    return (
      id: doc.id,
      name: name,
      startDate: startDate,
      endDate: endDate,
      durationDays: durationDays,
    );
  }

  Future _syncHealthDocument({
    required QueryDocumentSnapshot<Map<String, dynamic>> doc,
  }) async {
    final data = doc.data();

    final hasCycleData = data.containsKey('menstrualCycle');
    final cycleData = data['menstrualCycle'];
    String? menstrualCycleJson;

    if (hasCycleData && cycleData is Map) {
      final remoteCycleData = <String, dynamic>{};
      for (final entry in cycleData.entries) {
        final key = entry.key;
        if (key is String) {
          remoteCycleData[key] = entry.value;
        }
      }

      final existing = await (_db.select(
        _db.healthEntries,
      )..where((table) => table.docId.equals(doc.id))).getSingleOrNull();
      final localCycleData = _decodeCycleData(existing?.menstrualCycleJson);
      menstrualCycleJson = _encodeCycleData(
        _mergeRehydratedCycleData(remoteCycleData, localCycleData),
      );
    }

    final date = data.containsKey('date')
        ? _timestampToDate(data['date']) ?? DateTime.tryParse(doc.id)
        : null;

    // Legacy absolutes are never a trusted Water V2 snapshot, even on first login.
    // Existing water projections are owned exclusively by the typed V2 ACK path.
    final cleanMood = data.containsKey('mood')
        ? _sanitizeMood(data['mood']?.toString() ?? '')
        : null;

    final rawPillStatus = data['hasTakenPillToday'];
    final pillStatus =
        data.containsKey('hasTakenPillToday') && rawPillStatus is bool
        ? rawPillStatus
        : null;

    await _upsertHealthEntry(
      docId: doc.id,
      mood: cleanMood,
      hasTakenPillToday: pillStatus,
      menstrualCycleJson: menstrualCycleJson,
      date: date,
    );
  }
}
