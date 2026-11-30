import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/data/repositories/health_repository.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';
import 'package:life_os/features/health/services/local_medication_reminder.dart';

class _Reminder implements MedicationReminder {
  final scheduled = <String, (int, DateTime?)>{};
  final canceled = <String>[];
  bool allow = true;
  bool failCancellation = false;

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<bool> schedule(
    String medicationId,
    int minuteOfDay,
    DateTime? end,
  ) async {
    scheduled[medicationId] = (minuteOfDay, end);
    return true;
  }

  @override
  Future<void> cancel(String medicationId) async {
    if (failCancellation) throw StateError('Native cancellation unavailable');
    canceled.add(medicationId);
    scheduled.remove(medicationId);
  }

  @override
  Future<MedicationReminderStatus> status(String medicationId) async => (
    minuteOfDay: scheduled[medicationId]?.$1,
    armed: scheduled.containsKey(medicationId),
    allowed: allow,
    exact: true,
  );
}

void main() {
  late AppDatabase db;
  late CycleRepository repository;
  late _Reminder alarms;
  late bool authenticates;
  late bool routeCurrent;
  final now = DateTime(2026, 11, 26, 12);

  setUp(() {
    db = AppDatabase.forUser(
      identity: LocalDatabaseIdentity(
        'local-v1-608b9fe7-631e-4c6c-b4c5-51215632baab',
      ),
      executor: NativeDatabase.memory(),
      syncPolicy: DatabaseSyncPolicy.localOnly,
    );
    alarms = _Reminder();
    authenticates = false;
    routeCurrent = true;
    repository = CycleRepository(
      db,
      authenticate: () async => authenticates,
      clock: () => now,
      reminders: alarms,
    );
  });
  tearDown(() => db.close());

  Future<CycleAccess> open() async =>
      (await repository.openAccess(isCurrent: () => routeCurrent))!;

  test('guided activation preserves unknown duration and onset', () async {
    final access = await open();
    await repository.activate(
      access,
      setup: (
        lastStart: null,
        usualCycleDays: null,
        usualPeriodDays: null,
        contraceptiveTracking: false,
      ),
    );
    final snapshot = await repository.watch(access).first;
    final configuration = snapshot.configuration!;
    expect(configuration.enabled, isTrue);
    expect(configuration.usualCycleDays, 0);
    expect(configuration.usualPeriodDays, 0);
    expect(snapshot.periods, isEmpty);
    expect(
      estimateCycle(
        today: now,
        periodStarts: const [],
        usualCycleDays: configuration.usualCycleDays,
        usualPeriodDays: configuration.usualPeriodDays,
        contraceptiveTracking: configuration.contraceptive,
      ),
      isNull,
    );
  });

  test(
    'activation, changes and deletion preserve the rest of Health and invalidate old callbacks',
    () async {
      final access = await open();
      expect((await repository.watch(access).first).configuration, isNull);
      await expectLater(
        repository.saveDay(
          access,
          '2026-11-26',
          flow: 'Leve',
          symptoms: null,
          mood: null,
          contraceptiveTaken: false,
        ),
        throwsStateError,
      );
      await repository.activate(access);
      await repository.configure(access, 28, 5);
      await repository.savePeriod(access, '2026-10-10', '2026-10-14');
      await repository.savePeriod(access, '2026-11-07', null);
      await expectLater(
        repository.savePeriod(access, '2026-10-12', '2026-10-15'),
        throwsArgumentError,
      );
      await repository.savePeriod(
        access,
        '2026-11-07',
        '2026-11-11',
        previousStart: '2026-11-07',
      );
      await repository.setContraceptiveTracking(access, true);
      await repository.saveDay(
        access,
        '2026-11-22',
        flow: 'Leve',
        symptoms: 'Exemplo',
        mood: 'Neutro',
        contraceptiveTaken: true,
      );
      await repository.scheduleReminder(
        access,
        CycleReminderPurpose.personal,
        600,
        'Texto estritamente local',
      );
      final old = alarms.scheduled.keys.single;
      await repository.scheduleReminder(
        access,
        CycleReminderPurpose.personal,
        645,
        'Texto editado',
      );
      expect(alarms.canceled, isEmpty);
      expect(alarms.scheduled.entries.single.value.$1, 645);
      expect(alarms.scheduled.keys.single, old);
      await repository.scheduleReminder(
        access,
        CycleReminderPurpose.contraceptive,
        700,
        'Registro',
      );
      expect(alarms.scheduled, hasLength(2));
      expect(
        (await repository.watch(access).first).reminders.map(
          (row) => row.message,
        ),
        contains('Texto editado'),
      );

      await repository.deactivate(access);
      expect(alarms.scheduled, isEmpty);
      expect((await repository.watch(access).first).days, isEmpty);
      await repository.activate(access);
      expect(
        (await repository.watch(access).first).days.single.symptoms,
        'Exemplo',
      );
      final health = HealthRepository.local(db, now: () => now);
      await health.addWater();
      await health.updateMood('Focado');
      await repository.deleteHistory(access);
      final clean = await repository.watch(access).first;
      expect(clean.days, isEmpty);
      expect(clean.periods, isEmpty);
      expect(clean.reminders, isEmpty);
      expect(clean.configuration?.enabled, true);
      final healthModel = await health.getHealthStream().first;
      expect(healthModel.mood, 'Focado');
      expect(healthModel.waterIntakeMl, 250);
      expect(await db.select(db.syncQueueTable).get(), isEmpty);
    },
  );

  test(
    'protection refuses cancellation, rebinding and calls after the route revokes access',
    () async {
      final access = await open();
      await repository.activate(access);
      expect(await repository.changeProtection(access, true), false);
      authenticates = true;
      expect(await repository.changeProtection(access, true), true);
      expect(() => repository.watch(access), throwsStateError);
      authenticates = false;
      expect(await repository.openAccess(isCurrent: () => true), isNull);
      authenticates = true;
      final unlocked = await open();
      final other = CycleRepository(
        db,
        authenticate: () async => true,
        clock: () => now,
      );
      expect(() => other.watch(unlocked), throwsStateError);
      routeCurrent = false;
      expect(
        () => repository.savePeriod(unlocked, '2026-11-13', null),
        throwsStateError,
      );
      expect(await db.select(db.cyclePeriods).get(), isEmpty);
    },
  );

  test(
    'an access issued before protection is enabled cannot read or change protected records through another repository',
    () async {
      final unprotected = await open();
      await repository.activate(unprotected);
      await repository.savePeriod(unprotected, '2026-11-20', '2026-11-24');
      final other = CycleRepository(
        db,
        authenticate: () async => true,
        clock: () => now,
      );
      final authorizedOther = (await other.openAccess(isCurrent: () => true))!;
      expect(await other.changeProtection(authorizedOther, true), isTrue);
      await expectLater(repository.watch(unprotected).first, throwsStateError);
      await expectLater(
        repository.deleteHistory(unprotected),
        throwsStateError,
      );
      expect(await db.select(db.cyclePeriods).get(), hasLength(1));
    },
  );

  test(
    'denied permission and failed native cancellation preserve reminder ownership',
    () async {
      final access = await open();
      await repository.activate(access);
      alarms.allow = false;
      expect(
        await repository.scheduleReminder(
          access,
          CycleReminderPurpose.personal,
          700,
          'Exemplo',
        ),
        false,
      );
      expect(await db.select(db.cycleReminderEntries).get(), isEmpty);
      alarms.allow = true;
      await repository.scheduleReminder(
        access,
        CycleReminderPurpose.personal,
        700,
        'Exemplo',
      );
      alarms.failCancellation = true;
      await expectLater(repository.deleteHistory(access), throwsStateError);
      expect(alarms.scheduled, hasLength(1));
      expect(await db.select(db.cycleReminderEntries).get(), hasLength(1));
    },
  );

  test(
    'editing a medication keeps a name-only alarm and cancels a changed treatment window safely',
    () async {
      final health = HealthRepository.local(
        db,
        now: () => now,
        reminder: alarms,
      );
      await health.addMedication('Uso sintético', now, 15);
      final first = await db.select(db.medications).getSingle();
      final id = first.firestoreId;
      expect(await health.scheduleLocalMedicationReminder(id, 650), true);
      expect(
        await health.editLocalMedication(
          first.id,
          id,
          name: 'Novo nome',
          startDate: now,
          durationDays: 15,
        ),
        false,
      );
      expect(alarms.scheduled.keys, [id]);
      alarms.failCancellation = true;
      await expectLater(
        health.editLocalMedication(
          first.id,
          id,
          name: 'Recusado',
          startDate: now,
          durationDays: 8,
        ),
        throwsStateError,
      );
      expect((await db.select(db.medications).getSingle()).name, 'Novo nome');
      alarms.failCancellation = false;
      expect(
        await health.editLocalMedication(
          first.id,
          id,
          name: 'Prazo alterado',
          startDate: now,
          durationDays: 8,
        ),
        true,
      );
      expect(alarms.scheduled, isEmpty);
      final changed = await db.select(db.medications).getSingle();
      expect(changed.firestoreId, id);
      expect(changed.durationDays, 8);
    },
  );

  test(
    'editing and deleting mood and symptoms leave hydration intact',
    () async {
      final health = HealthRepository.local(db, now: () => now);
      await health.addWater();
      await health.updateMood('Focado');
      await health.saveLocalObservation(
        day: '2026-11-26',
        symptoms: 'Observação',
      );
      expect(
        (await health.watchLocalObservations().first).single.mood,
        'Focado',
      );
      await health.saveLocalObservation(
        day: '2026-11-26',
        symptoms: 'Atualizado',
        mood: 'Neutro',
        updateMood: true,
      );
      expect((await health.watchLocalObservations().first).single, (
        day: '2026-11-26',
        mood: 'Neutro',
        symptoms: 'Atualizado',
      ));
      await health.saveLocalObservation(
        day: '2026-11-26',
        symptoms: null,
        updateMood: true,
      );
      expect(await health.watchLocalObservations().first, isEmpty);
      expect((await health.getHealthStream().first).waterIntakeMl, 250);
    },
  );

  test(
    'legacy cycle data survives opt-in and is removed only by an explicit history deletion',
    () async {
      final health = HealthRepository.local(db, now: () => now);
      await health.addWater();
      await db.customStatement(
        'UPDATE health_entries SET menstrual_cycle_json = ?, has_taken_pill_today = 1 WHERE doc_id = ?',
        [
          '{"isEnabled":true,"cycleLengthDays":28,"periodLengthDays":5,"lastPeriodStart":"2026-11-20"}',
          '2026-11-26',
        ],
      );
      final before = await db.select(db.healthEntries).getSingle();
      final access = await open();
      await repository.activate(access);
      final data = await repository.watch(access).first;
      expect(data.periods.single.startDay, '2026-11-20');
      expect(data.days.single.contraceptiveTaken, isTrue);
      expect(await db.select(db.healthEntries).getSingle(), before);
      await repository.deleteHistory(access);
      final remaining = await db.select(db.healthEntries).getSingle();
      expect(remaining.menstrualCycleJson, isNull);
      expect(remaining.hasTakenPillToday, isFalse);
      expect(remaining.waterIntakeMl, 250);
    },
  );

  test(
    'forecasts use civil dates across leap years and suppress uncertainty',
    () {
      final dates = [
        DateTime(2023, 11, 9),
        DateTime(2023, 12, 7),
        DateTime(2024, 1, 4),
        DateTime(2024, 2, 1),
      ];
      CycleForecast? predict({
        List<DateTime>? starts,
        DateTime? today,
        int usual = 28,
        bool contraception = false,
      }) => estimateCycle(
        today: today ?? DateTime(2024, 2, 10),
        periodStarts: starts ?? dates,
        usualCycleDays: usual,
        usualPeriodDays: 5,
        contraceptiveTracking: contraception,
      );
      expect(predict()?.nextPeriod, DateTime.utc(2024, 2, 29));
      expect(predict()?.predictedPeriodEnd, DateTime.utc(2024, 3, 4));
      expect(predict()?.ovulation, DateTime.utc(2024, 2, 15));
      expect(predict(contraception: true)?.ovulation, isNull);
      expect(predict(starts: dates.take(2).toList()), isNull);
      expect(
        predict(
          starts: dates.take(3).toList(),
          today: DateTime(2024, 1, 19),
        )?.ovulation,
        isNull,
      );
      expect(
        predict(
          starts: [...dates.take(3), DateTime(2024, 2, 13)],
          today: DateTime(2024, 2, 15),
        ),
        isNull,
      );
      expect(predict(today: DateTime(2024, 4, 1)), isNull);
      expect(predict(usual: 50), isNull);
      expect(cycleDayKey(DateTime(2024, 11, 3, 23, 59)), '2024-11-03');
    },
  );
}
