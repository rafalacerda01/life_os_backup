import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/notifications/data/repositories/local_notification_inbox.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:life_os/features/notifications/domain/models/notification_model.dart';

void main() {
  final identity = LocalDatabaseIdentity(
    'local-v1-123e4567-e89b-42d3-a456-426614174000',
  );

  test(
    'reading and dismissing a notice preserves the module commitment',
    () async {
      final db = AppDatabase.forUser(
        identity: identity,
        executor: NativeDatabase.memory(),
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );
      addTearDown(db.close);
      final day = DateTime(2026, 11, 30);
      final tomorrow = DateTime(2026, 12, 1);
      await db
          .into(db.subjects)
          .insert(
            SubjectsCompanion.insert(
              id: 'exam-test',
              title: 'Disciplina local',
              cardsToReview: 0,
              streakDays: 0,
              progress: 0,
              hasExam: true,
              examDate: Value(day.millisecondsSinceEpoch),
            ),
          );
      final inbox = LocalNotificationInbox(db);
      final exam = (await inbox.reconcileWithCommitments(day)).single;
      expect(exam.isCompleted, isFalse);
      final notice = (await inbox.getLocalNotifications()).single;
      await inbox.markAsRead(notice);
      expect((await inbox.getLocalNotifications()).single.isRead, isTrue);
      expect(
        (await inbox.reconcileWithCommitments(day)).single.isCompleted,
        isFalse,
      );
      await inbox.dismiss(notice);
      expect(
        (await inbox.reconcileWithCommitments(day)).single.title,
        exam.title,
      );
      expect(await inbox.getLocalNotifications(), isEmpty);

      await db
          .update(db.subjects)
          .write(
            SubjectsCompanion(examDate: Value(tomorrow.millisecondsSinceEpoch)),
          );
      expect(
        (await inbox.reconcileWithCommitments(day)).single.dueDate,
        tomorrow,
      );
      expect((await inbox.getLocalNotifications()).single.isRead, isFalse);
      await db
          .update(db.subjects)
          .write(const SubjectsCompanion(hasExam: Value(false)));
      expect(await inbox.reconcileWithCommitments(tomorrow), isEmpty);
      expect(await inbox.getLocalNotifications(), isEmpty);
    },
  );

  test(
    'bulk dismissal keeps unread, changed occurrences and later reads',
    () async {
      final db = AppDatabase.forUser(
        identity: identity,
        executor: NativeDatabase.memory(),
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );
      addTearDown(db.close);
      final day = DateTime(2026, 12, 13);
      final inbox = LocalNotificationInbox(db);
      NotificationModel notice(String name, DateTime due) => NotificationModel(
        id: 'task_due_$name',
        title: 'Tarefa sintética',
        description: '',
        priority: 'normal',
        moduleType: 'tasks',
        route: '/tasks',
        isRead: false,
        isCompleted: false,
        createdAt: day,
        dueDate: due,
      );
      final read = notice('read', day);
      final changed = notice('changed', day);
      final unread = notice('unread', day);
      final later = notice('later', day);
      for (final card in [read, changed, unread, later]) {
        await inbox.saveLocalNotification(card);
      }
      await inbox.markAsRead(read);
      await inbox.markAsRead(changed);
      final snapshot = await inbox.getLocalNotifications();
      await inbox.markAsRead(later);
      await inbox.saveLocalNotification(
        notice('changed', DateTime(2026, 12, 14)),
      );

      expect(await inbox.dismissRead(snapshot), 1);
      expect(await inbox.dismissRead(snapshot), 0);
      final retained = await inbox.getLocalNotifications();
      expect(
        retained.map((card) => card.id),
        unorderedEquals([changed.id, unread.id, later.id]),
      );
      expect(
        retained.singleWhere((card) => card.id == unread.id).isRead,
        false,
      );
      expect(retained.singleWhere((card) => card.id == later.id).isRead, true);
      expect(
        retained.singleWhere((card) => card.id == changed.id).dueDate,
        DateTime(2026, 12, 14),
      );
      await inbox.saveLocalNotification(read);
      expect(
        (await inbox.getLocalNotifications()).any((card) => card.id == read.id),
        false,
      );
      expect(await db.select(db.syncQueueTable).get(), isEmpty);
    },
  );

  test('refuses databases with remote sync policy', () {
    final db = AppDatabase.forUser(
      identity: LocalDatabaseIdentity('synthetic-uid'),
      executor: NativeDatabase.memory(),
    );
    addTearDown(db.close);
    expect(() => LocalNotificationInbox(db), throwsArgumentError);
  });

  test(
    'derives local occurrences and preserves a historical queue across reopen',
    () async {
      final root = await Directory.systemTemp.createTemp('lifeos-local-inbox-');
      addTearDown(() => root.delete(recursive: true));
      final file = File('${root.path}/synthetic.sqlite');
      final today = DateTime(2026, 11, 19);
      final tomorrow = DateTime(2026, 11, 20);
      AppDatabase open() => AppDatabase.forUser(
        identity: identity,
        executor: NativeDatabase(file),
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );

      final seed = open();
      await seed
          .into(seed.subjects)
          .insert(
            SubjectsCompanion.insert(
              id: 'inbox-exam',
              title: 'Prova sintética',
              cardsToReview: 0,
              streakDays: 0,
              progress: 0,
              hasExam: true,
              examDate: Value(today.millisecondsSinceEpoch),
            ),
          );
      await seed
          .into(seed.habits)
          .insert(
            HabitsCompanion.insert(
              id: 'inbox-habit',
              title: 'Hábito sintético',
              completedDates: '[]',
            ),
          );
      await seed
          .into(seed.medications)
          .insert(
            MedicationsCompanion.insert(
              firestoreId: 'inbox-treatment',
              name: 'Tratamento sintético',
              startDate: today,
              endDate: Value(tomorrow),
            ),
          );
      await seed.close();

      // Model a historical row predating the per-connection SQL guards.
      final fixture = sqlite.sqlite3.open(file.path);
      try {
        fixture.execute(
          'INSERT INTO sync_queue_table (owner_uid, collection, doc_id, operation_type, payload_json, created_at) '
          'VALUES (?, ?, ?, ?, ?, ?)',
          ['synthetic-uid', 'tasks', 'historical', 'create', '{}', 123],
        );
      } finally {
        fixture.dispose();
      }

      final db = open();
      late final SyncQueueTableData originalQueueRow;
      try {
        final inbox = LocalNotificationInbox(db);
        originalQueueRow = (await db.select(db.syncQueueTable).get()).single;
        await Future.wait([
          inbox.reconcile(today: today),
          inbox.reconcile(today: today),
        ]);
        final cards = await inbox.watch().first;
        expect(
          cards.map((row) => row.id),
          unorderedEquals([
            'exam_inbox-exam',
            'habit_inbox-habit',
            'health_med_inbox-treatment',
          ]),
        );
        final habit = cards.singleWhere((row) => row.moduleType == 'habits');
        final exam = cards.singleWhere((row) => row.moduleType == 'studies');
        final medication = cards.singleWhere(
          (row) => row.moduleType == 'health',
        );
        await inbox.markAsRead(exam);
        await inbox.markAsCompleted(medication);
        await inbox.dismiss(habit);
        await inbox.reconcile(today: today);
        final after = await inbox.getLocalNotifications();
        expect(after.singleWhere((row) => row.id == exam.id).isRead, isTrue);
        expect(
          after.singleWhere((row) => row.id == medication.id).isCompleted,
          isTrue,
        );
        expect(after.map((row) => row.id), isNot(contains(habit.id)));
        expect(
          (await db.select(db.syncQueueTable).get()).single,
          originalQueueRow,
        );
      } finally {
        await db.close();
      }

      final reopened = open();
      addTearDown(reopened.close);
      final inbox = LocalNotificationInbox(reopened);
      await inbox.reconcile(today: tomorrow);
      final cards = await inbox.getLocalNotifications();
      final newHabit = cards.singleWhere((row) => row.moduleType == 'habits');
      expect(newHabit.dueDate, tomorrow);
      expect(newHabit.isCompleted, isFalse);
      expect(cards.where((row) => row.moduleType == 'studies'), isEmpty);
      expect(
        cards.singleWhere((row) => row.moduleType == 'health').isCompleted,
        isTrue,
      );
      await expectLater(
        inbox.dismiss(newHabit.copyWith(dueDate: today)),
        throwsStateError,
      );
      expect(
        (await inbox.getLocalNotifications()).map((row) => row.id),
        contains(newHabit.id),
      );
      expect(
        (await reopened.select(reopened.notificationDismissals).get())
            .single
            .notificationId,
        newHabit.id,
      );
      expect(
        (await reopened.select(reopened.syncQueueTable).get()).single,
        originalQueueRow,
      );
    },
  );
  test(
    'local commitments follow edits, source completion and day changes',
    () async {
      final db = AppDatabase.forUser(
        identity: identity,
        executor: NativeDatabase.memory(),
        syncPolicy: DatabaseSyncPolicy.localOnly,
      );
      addTearDown(db.close);
      final inbox = LocalNotificationInbox(db);
      final today = DateTime(2026, 11, 30);
      final tomorrow = DateTime(2026, 12, 1);
      await db
          .into(db.subjects)
          .insert(
            SubjectsCompanion.insert(
              id: 'subject',
              title: 'Disciplina',
              cardsToReview: 0,
              streakDays: 0,
              progress: 0,
              hasExam: true,
              examDate: Value(
                today.add(const Duration(hours: 8)).millisecondsSinceEpoch,
              ),
            ),
          );
      await db
          .into(db.flashcards)
          .insert(
            FlashcardsCompanion.insert(
              id: 'review',
              subjectId: 'subject',
              question: 'Q',
              answer: 'A',
            ),
          );
      await db
          .into(db.taskTable)
          .insert(
            TaskTableCompanion.insert(
              id: 'task',
              title: 'Tarefa',
              priority: 'medium',
              date: today,
            ),
          );

      Future<Map<String, NotificationModel>> cards(DateTime day) async {
        await inbox.reconcile(today: day, includeCommitments: true);
        return {
          for (final card in await inbox.getLocalNotifications()) card.id: card,
        };
      }

      final initial = await cards(today);
      expect(
        initial.keys,
        unorderedEquals([
          'exam_subject',
          'task_due_task',
          'study_review_daily',
        ]),
      );
      expect(initial['exam_subject']!.description, contains('prova é hoje'));
      expect(initial['study_review_daily']!.description, '1 revisão pendente.');
      await inbox.markAsRead(initial['task_due_task']!);
      final read = (await cards(today))['task_due_task']!;
      expect(read.isRead, isTrue);
      expect(read.isCompleted, isFalse);

      await db
          .update(db.taskTable)
          .write(const TaskTableCompanion(isCompleted: Value(true)));
      await db
          .update(db.flashcards)
          .write(
            FlashcardsCompanion(
              lastReviewed: Value(today.millisecondsSinceEpoch),
            ),
          );
      final completed = await cards(today);
      expect(completed['task_due_task']!.isCompleted, isTrue);
      expect(completed['study_review_daily']!.isCompleted, isTrue);
      await db
          .update(db.taskTable)
          .write(const TaskTableCompanion(isCompleted: Value(false)));
      expect((await cards(today))['task_due_task']!.isCompleted, isFalse);

      await inbox.dismiss(initial['exam_subject']!);
      expect((await cards(today)).containsKey('exam_subject'), isFalse);
      await db
          .update(db.subjects)
          .write(
            SubjectsCompanion(examDate: Value(tomorrow.millisecondsSinceEpoch)),
          );
      expect(
        (await cards(today))['exam_subject']!.description,
        contains('prova é amanhã'),
      );
      final nextDay = await cards(tomorrow);
      expect(nextDay['exam_subject']!.description, contains('prova é hoje'));
      expect(nextDay['study_review_daily']!.isCompleted, isFalse);
      await db.delete(db.subjects).go();
      expect((await cards(tomorrow)).containsKey('exam_subject'), isFalse);
    },
  );
}
