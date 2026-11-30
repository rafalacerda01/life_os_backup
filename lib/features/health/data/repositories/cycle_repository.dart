import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';
import 'package:uuid/uuid.dart';

enum CycleReminderPurpose { personal, contraceptive }

typedef CycleSnapshot = ({
  CycleConfiguration? configuration,
  List<CyclePeriod> periods,
  List<CycleDailyRecord> days,
  List<CycleReminderEntry> reminders,
});

final class CycleAccess {
  CycleAccess._(
    this._repository,
    this._generation,
    this._isCurrent,
    this._authenticated,
  );

  final CycleRepository _repository;
  final int _generation;
  final bool Function() _isCurrent;
  final bool _authenticated;

  void _require(CycleRepository owner) {
    if (!identical(_repository, owner) ||
        _generation != owner._generation ||
        !_isCurrent()) {
      throw StateError('Acesso ao acompanhamento expirado.');
    }
  }
}

typedef CycleActivationOptions = ({
  String? lastStart,
  int? usualCycleDays,
  int? usualPeriodDays,
  bool contraceptiveTracking,
});

final class CycleRepository {
  CycleRepository(
    this._db, {
    required this._authenticate,
    required this._clock,
    this._reminders,
  }) {
    if (!_db.isLocalOnly) throw StateError('LOCAL_PROFILE_REQUIRED');
  }

  static const _configurationId = 1;
  static const flows = ['Leve', 'Moderado', 'Intenso'];
  final AppDatabase _db;
  final Future<bool> Function() _authenticate;
  final DateTime Function() _clock;
  final MedicationReminder? _reminders;
  int _generation = 0;

  bool get supportsReminders => _reminders != null;
  String get _today => cycleDayKey(_clock());

  Future<CycleAccess?> openAccess({required bool Function() isCurrent}) async {
    final generation = ++_generation;
    final protected = await _protectionEnabled();
    if (protected && !await _authenticate()) return null;
    return isCurrent() && generation == _generation
        ? CycleAccess._(this, generation, isCurrent, protected)
        : null;
  }

  Future<bool> _protectionEnabled() async {
    final protected = _db.cycleConfigurations.protected;
    final policy =
        await (_db.selectOnly(_db.cycleConfigurations)
              ..addColumns([protected])
              ..where(_db.cycleConfigurations.id.equals(_configurationId)))
            .getSingleOrNull();
    return policy?.read(protected) == true;
  }

  Future<void> _requireAuthorized(CycleAccess access) async {
    access._require(this);
    if (!access._authenticated && await _protectionEnabled()) {
      throw StateError('Acesso ao acompanhamento expirado.');
    }
    access._require(this);
  }

  Future<CycleConfiguration?> _configuration() => (_db.select(
    _db.cycleConfigurations,
  )..where((row) => row.id.equals(_configurationId))).getSingleOrNull();

  Stream<CycleSnapshot> watch(CycleAccess access) {
    access._require(this);
    return _db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _db.cycleConfigurations,
            _db.cyclePeriods,
            _db.cycleDailyRecords,
            _db.cycleReminderEntries,
          },
        )
        .watch()
        .asyncMap((_) async {
          access._require(this);
          final data = await _db.transaction(() async {
            await _requireAuthorized(access);
            final config = await _configuration();
            if (config == null || !config.enabled) {
              return (
                configuration: config,
                periods: <CyclePeriod>[],
                days: <CycleDailyRecord>[],
                reminders: <CycleReminderEntry>[],
              );
            }
            return (
              configuration: config,
              periods: await (_db.select(
                _db.cyclePeriods,
              )..orderBy([(row) => OrderingTerm.desc(row.startDay)])).get(),
              days: await (_db.select(
                _db.cycleDailyRecords,
              )..orderBy([(row) => OrderingTerm.desc(row.day)])).get(),
              reminders: await _db.select(_db.cycleReminderEntries).get(),
            );
          });
          access._require(this);
          return data;
        });
  }

  Future<T> _write<T>(CycleAccess access, Future<T> Function() operation) {
    access._require(this);
    final ticket = _db.localMutations.capture(expectedUid: _db.identity!.uid);
    return _db.transaction(
      () async {
        await _requireAuthorized(access);
        final result = await operation();
        access._require(this);
        return result;
      },
      admission: ticket,
      waitForReopen: false,
    );
  }

  Future<CycleConfiguration> _requireEnabled() async {
    final config = await _configuration();
    if (config == null || !config.enabled)
      throw StateError('Acompanhamento desativado.');
    return config;
  }

  Future<void> activate(
    CycleAccess access, {
    CycleActivationOptions? setup,
  }) => _write(access, () async {
    final current = await _configuration();
    final table = _db.cycleConfigurations;
    if (current != null) {
      await (_db.update(table)..where((row) => row.id.equals(_configurationId)))
          .write(const CycleConfigurationsCompanion(enabled: Value(true)));
      return;
    }
    final entries = _db.healthEntries;
    final old =
        await (_db.select(entries)
              ..where((row) => row.menstrualCycleJson.isNotNull())
              ..orderBy([(row) => OrderingTerm.desc(row.date)])
              ..limit(1))
            .getSingleOrNull();
    final legacy = old == null ? null : _readLegacy(old.menstrualCycleJson);
    final oldCycle = legacy?['cycleLengthDays'];
    final oldPeriod = legacy?['periodLengthDays'];
    final compatible =
        oldCycle is int &&
        oldPeriod is int &&
        _validConfiguration(oldCycle, oldPeriod);
    final start = legacy?['lastPeriodStart'];
    final day = start is String && start.length >= 10
        ? start.substring(0, 10)
        : null;
    final hasLegacyStart =
        day != null && _validDay(day) && day.compareTo(_today) <= 0;
    final requestedStart = setup?.lastStart;
    if (requestedStart != null &&
        (!_validDay(requestedStart) || requestedStart.compareTo(_today) > 0)) {
      throw ArgumentError('Informe uma data de início válida até hoje.');
    }
    if (hasLegacyStart && requestedStart != null && requestedStart != day) {
      throw ArgumentError(
        'Há um início registrado no histórico. Deixe a data em branco para preservá-lo e revise o registro no calendário.',
      );
    }
    final usualCycle =
        setup?.usualCycleDays ??
        (compatible
            ? oldCycle
            : setup == null
            ? 28
            : 0);
    final usualPeriod =
        setup?.usualPeriodDays ??
        (compatible
            ? oldPeriod
            : setup == null
            ? 5
            : 0);
    if ((setup?.usualCycleDays != null &&
            (usualCycle < 21 || usualCycle > 45)) ||
        (setup?.usualPeriodDays != null &&
            (usualPeriod < 1 || usualPeriod > 10))) {
      throw ArgumentError(
        'Informe durações válidas ou deixe o campo em branco.',
      );
    }
    final startDay = requestedStart ?? (hasLegacyStart ? day : null);
    await _db
        .into(table)
        .insert(
          CycleConfigurationsCompanion.insert(
            id: const Value(_configurationId),
            enabled: true,
            usualCycleDays: usualCycle,
            usualPeriodDays: usualPeriod,
            contraceptive: Value(setup?.contraceptiveTracking ?? false),
          ),
        );
    if (startDay != null) {
      // The onboarding and legacy model provide an onset, without a confirmed end.
      await _db
          .into(_db.cyclePeriods)
          .insert(CyclePeriodsCompanion.insert(startDay: startDay));
    }
    if (old != null) {
      final tracked = await (_db.select(
        entries,
      )..where((row) => row.hasTakenPillToday.equals(true))).get();
      for (final row in tracked.where((row) => _validDay(row.docId))) {
        await _db
            .into(_db.cycleDailyRecords)
            .insert(
              CycleDailyRecordsCompanion.insert(
                day: row.docId,
                contraceptiveTaken: const Value(true),
              ),
            );
      }
      // Keep legacy records until the user explicitly deletes the history.
    }
  });

  Map<String, dynamic>? _readLegacy(String? value) {
    if (value == null) return null;
    try {
      final parsed = jsonDecode(value);
      return parsed is Map<String, dynamic> ? parsed : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _clearLegacyFields() async {
    await (_db.update(_db.healthEntries)..where(
          (row) =>
              row.menstrualCycleJson.isNotNull() |
              row.hasTakenPillToday.equals(true),
        ))
        .write(
          const HealthEntriesCompanion(
            menstrualCycleJson: Value(null),
            hasTakenPillToday: Value(false),
          ),
        );
  }

  Future<void> deactivate(CycleAccess access) => _write(access, () async {
    await _cancelAll();
    await (_db.update(_db.cycleConfigurations)
          ..where((row) => row.id.equals(_configurationId)))
        .write(const CycleConfigurationsCompanion(enabled: Value(false)));
  });

  Future<bool> changeProtection(CycleAccess access, bool enabled) async {
    access._require(this);
    if (!await _authenticate()) return false;
    await _write(access, () async {
      await _requireEnabled();
      await (_db.update(_db.cycleConfigurations)
            ..where((row) => row.id.equals(_configurationId)))
          .write(CycleConfigurationsCompanion(protected: Value(enabled)));
    });
    _generation++;
    return true;
  }

  bool _validConfiguration(int cycle, int period) =>
      cycle >= 15 &&
      cycle <= 120 &&
      period >= 1 &&
      period <= 30 &&
      period < cycle;

  Future<void> configure(CycleAccess access, int cycle, int period) {
    if (!_validConfiguration(cycle, period)) {
      throw ArgumentError(
        'Informe um ciclo de 15 a 120 dias e uma menstruação de até 30 dias, menor que o ciclo.',
      );
    }
    return _write(access, () async {
      await _requireEnabled();
      await (_db.update(
        _db.cycleConfigurations,
      )..where((row) => row.id.equals(_configurationId))).write(
        CycleConfigurationsCompanion(
          usualCycleDays: Value(cycle),
          usualPeriodDays: Value(period),
        ),
      );
    });
  }

  bool _validDay(String date) {
    final parsed = DateTime.tryParse(date);
    return parsed != null &&
        parsed.year >= 1900 &&
        parsed.year <= 2100 &&
        cycleDayKey(parsed) == date;
  }

  void _validateRecordedDay(String day) {
    if (!_validDay(day) || day.compareTo(_today) > 0)
      throw ArgumentError('Informe uma data válida até hoje.');
  }

  Future<void> savePeriod(
    CycleAccess access,
    String start,
    String? end, {
    String? previousStart,
  }) {
    _validateRecordedDay(start);
    if (end != null) {
      _validateRecordedDay(end);
      if (end.compareTo(start) < 0)
        throw ArgumentError('O término deve ocorrer a partir do início.');
    }
    return _write(access, () async {
      await _requireEnabled();
      final periods = _db.cyclePeriods;
      final rows = await _db.select(periods).get();
      if (previousStart != null &&
          !rows.any((row) => row.startDay == previousStart)) {
        throw StateError('Menstruação indisponível.');
      }
      final overlaps = rows
          .where((row) => row.startDay != previousStart)
          .any(
            (row) =>
                (end == null || row.startDay.compareTo(end) <= 0) &&
                (row.endDay == null || row.endDay!.compareTo(start) >= 0),
          );
      if (overlaps)
        throw ArgumentError(
          'O período se sobrepõe a uma menstruação registrada.',
        );
      if (previousStart != null) {
        await (_db.delete(
          periods,
        )..where((row) => row.startDay.equals(previousStart))).go();
      }
      await _db
          .into(periods)
          .insert(
            CyclePeriodsCompanion.insert(startDay: start, endDay: Value(end)),
          );
    });
  }

  Future<void> deletePeriod(CycleAccess access, String start) =>
      _write(access, () async {
        await _requireEnabled();
        await (_db.delete(
          _db.cyclePeriods,
        )..where((row) => row.startDay.equals(start))).go();
      });

  Future<void> saveDay(
    CycleAccess access,
    String day, {
    required String? flow,
    required String? symptoms,
    required String? mood,
    required bool contraceptiveTaken,
  }) {
    _validateRecordedDay(day);
    final cleanSymptoms = InputSanitizer.sanitize(symptoms);
    final cleanMood = InputSanitizer.sanitize(mood);
    if ((flow != null && !flows.contains(flow)) ||
        cleanSymptoms.length > 500 ||
        cleanMood.length > 40) {
      throw ArgumentError(
        'Confira o fluxo, o humor e os sintomas registrados.',
      );
    }
    return _write(access, () async {
      final config = await _requireEnabled();
      final table = _db.cycleDailyRecords;
      final prior = await (_db.select(
        table,
      )..where((row) => row.day.equals(day))).getSingleOrNull();
      if (!config.contraceptive &&
          contraceptiveTaken &&
          prior?.contraceptiveTaken != true) {
        throw StateError('Controle de anticoncepcional desativado.');
      }
      if (flow == null &&
          cleanSymptoms.isEmpty &&
          cleanMood.isEmpty &&
          !contraceptiveTaken) {
        await (_db.delete(table)..where((row) => row.day.equals(day))).go();
        return;
      }
      await _db
          .into(table)
          .insertOnConflictUpdate(
            CycleDailyRecordsCompanion.insert(
              day: day,
              flow: Value(flow),
              symptoms: Value(cleanSymptoms.isEmpty ? null : cleanSymptoms),
              mood: Value(cleanMood.isEmpty ? null : cleanMood),
              contraceptiveTaken: Value(contraceptiveTaken),
            ),
          );
    });
  }

  Future<void> deleteDay(CycleAccess access, String day) =>
      _write(access, () async {
        await _requireEnabled();
        await (_db.delete(
          _db.cycleDailyRecords,
        )..where((row) => row.day.equals(day))).go();
      });

  Future<void> setContraceptiveTracking(CycleAccess access, bool enabled) =>
      _write(access, () async {
        await _requireEnabled();
        if (!enabled) await _removeReminder(CycleReminderPurpose.contraceptive);
        await (_db.update(_db.cycleConfigurations)
              ..where((row) => row.id.equals(_configurationId)))
            .write(CycleConfigurationsCompanion(contraceptive: Value(enabled)));
      });

  Future<bool> scheduleReminder(
    CycleAccess access,
    CycleReminderPurpose purpose,
    int minute,
    String message,
  ) async {
    access._require(this);
    final native =
        _reminders ?? (throw StateError('Agendamento indisponível.'));
    final clean = InputSanitizer.sanitize(message);
    if (minute < 0 || minute >= 1440 || clean.length > 120)
      throw ArgumentError('Confira a hora e o texto do lembrete.');
    if (!await native.requestPermission()) return false;
    // Preserve the native delivery ledger on edits by keeping the opaque ID.
    // Persist ownership before asking Android to arm a newly configured reminder.
    final opaque = await _write(access, () async {
      final config = await _requireEnabled();
      if (purpose == CycleReminderPurpose.contraceptive &&
          !config.contraceptive) {
        throw StateError('Controle de anticoncepcional desativado.');
      }
      final previous = await _reminderFor(purpose);
      final id = previous?.opaqueId ?? const Uuid().v4();
      await _db
          .into(_db.cycleReminderEntries)
          .insertOnConflictUpdate(
            CycleReminderEntriesCompanion.insert(
              purpose: purpose.name,
              opaqueId: id,
              minute: minute,
              message: clean,
            ),
          );
      return id;
    });
    return _write(access, () async {
      await _requireEnabled();
      final current = await _reminderFor(purpose);
      if (current == null ||
          current.opaqueId != opaque ||
          current.minute != minute ||
          current.message != clean) {
        throw StateError('O lembrete mudou. Atualize e tente novamente.');
      }
      return native.schedule(opaque, minute, null);
    });
  }

  Future<CycleReminderEntry?> _reminderFor(CycleReminderPurpose purpose) =>
      (_db.select(
        _db.cycleReminderEntries,
      )..where((row) => row.purpose.equals(purpose.name))).getSingleOrNull();

  Future<MedicationReminderStatus?> reminderStatus(
    CycleAccess access,
    CycleReminderPurpose purpose,
  ) async {
    await _requireAuthorized(access);
    final entry = await _reminderFor(purpose);
    access._require(this);
    final status = entry == null
        ? null
        : await _reminders?.status(entry.opaqueId);
    access._require(this);
    return status;
  }

  Future<void> cancelReminder(
    CycleAccess access,
    CycleReminderPurpose purpose,
  ) => _write(access, () => _removeReminder(purpose));

  Future<void> _removeReminder(CycleReminderPurpose purpose) async {
    final current = await _reminderFor(purpose);
    if (current == null) return;
    final native =
        _reminders ?? (throw StateError('Agendamento indisponível.'));
    await native.cancel(current.opaqueId);
    await (_db.delete(
      _db.cycleReminderEntries,
    )..where((row) => row.purpose.equals(purpose.name))).go();
  }

  Future<void> _cancelAll() async {
    for (final purpose in CycleReminderPurpose.values) {
      await _removeReminder(purpose);
    }
  }

  Future<void> deleteHistory(CycleAccess access) => _write(access, () async {
    await _cancelAll();
    await _db.delete(_db.cycleDailyRecords).go();
    await _db.delete(_db.cyclePeriods).go();
    await _clearLegacyFields();
  });
}
