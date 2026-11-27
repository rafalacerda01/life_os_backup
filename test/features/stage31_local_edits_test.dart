import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/goals/data/models/local/repositories/goal_repository.dart';
import 'package:life_os/features/habits/data/repositories/habits_repository.dart';
import 'package:life_os/features/health/data/repositories/health_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/features/study/data/study_repository.dart';

void main() {
  final identity = LocalDatabaseIdentity(
    'local-v1-f9a395fe-3a0e-4204-86c9-a59a6381cc20',
  );
  late AppDatabase db;
  late HabitsRepository habits;
  late GoalRepository goals;
  late StudyRepository study;

  setUp(() {
    db = AppDatabase.forUser(
      identity: identity,
      executor: NativeDatabase.memory(),
      syncPolicy: DatabaseSyncPolicy.localOnly,
    );
    habits = HabitsRepository.local(db);
    goals = GoalRepository.local(db);
    study = StudyRepository.local(
      db,
      reviewNow: () => DateTime(2026, 11, 26, 12),
    );
  });
  tearDown(() => db.close());

  test(
    'habit edits at full quota preserve dates during a concurrent toggle and cannot resurrect a deletion',
    () async {
      for (var index = 0; index < 3; index++) {
        await habits.addHabit('Hábito $index');
      }
      await expectLater(
        habits.addHabit('Quarto'),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      final original = (await habits.getHabitsStream().first).first;
      await Future.wait([
        habits.editLocalHabit(original.id, 'Alterado'),
        habits.toggleHabitDate(original.id, '2026-11-26', []),
      ]);
      final edited = (await habits.getHabitsStream().first).singleWhere(
        (row) => row.id == original.id,
      );
      expect(edited.title, 'Alterado');
      expect(edited.completedDates, ['2026-11-26']);
      await habits.toggleHabitDate(original.id, '2026-11-26', []);
      expect(
        (await habits.getHabitsStream().first)
            .firstWhere((row) => row.id == original.id)
            .completedDates,
        isEmpty,
      );
      final deletion = habits.deleteHabit(original.id, edited.title);
      final lateEdit = expectLater(
        habits.editLocalHabit(original.id, 'Fora do prazo'),
        throwsStateError,
      );
      await Future.wait([deletion, lateEdit]);
      expect(
        (await habits.getHabitsStream().first).where(
          (row) => row.id == original.id,
        ),
        isEmpty,
      );
      expect(await db.select(db.syncQueueTable).get(), isEmpty);
    },
  );

  test(
    'goal edits preserve progress and identity, and reject a lower target at full quota',
    () async {
      for (var index = 0; index < 3; index++) {
        await goals.createGoal('Meta $index', 'DIÁRIA', 4);
      }
      final original = (await goals.getGoalsStream().first).first;
      await goals.changeLocalGoalProgress(original.id, 1);
      await goals.changeLocalGoalProgress(original.id, 1);
      await expectLater(
        goals.editLocalGoal(original.id, 'Inválida', 'SEMANAL', 1),
        throwsArgumentError,
      );
      await goals.editLocalGoal(original.id, 'Válida', 'SEMANAL', 3);
      await goals.resetExpiredGoalCycle(original.id);
      final edited = (await goals.getGoalsStream().first).singleWhere(
        (row) => row.id == original.id,
      );
      expect(edited.title, 'Válida');
      expect(edited.period, 'SEMANAL');
      expect(edited.createdAt, original.createdAt);
      expect(edited.currentValue, 2);
      expect(edited.targetValue, 3);
      await goals.changeLocalGoalProgress(original.id, 1);
      expect(
        (await goals.getGoalsStream().first)
            .singleWhere((row) => row.id == original.id)
            .currentValue,
        3,
      );
      expect(await db.select(db.syncQueueTable).get(), isEmpty);
    },
  );

  test(
    'study edits preserve review and focus data and deleting a pending card refreshes counters',
    () async {
      for (var index = 0; index < 3; index++) {
        await study.createSubject('Disciplina $index');
      }
      final original = (await study.getSubjectsStream().first).first;
      await study.addFlashcard(original.id, 'Pergunta revisada', 'Resposta A');
      await study.addFlashcard(original.id, 'Pergunta pendente', 'Resposta B');
      final cards = await study.watchLocalSubjectCards(original.id).first;
      final reviewed = cards.singleWhere(
        (row) => row.question == 'Pergunta revisada',
      );
      final due = cards.singleWhere((row) => row.id != reviewed.id);
      await study.completeCard(reviewed.id);
      await study.addStudyTime(original.id, 120);
      final beforeEdit = await study.getStudyStatsStream().first;
      await study.editLocalSubject(
        original.id,
        'Alterada',
        hasExam: true,
        examDate: DateTime(2026, 12, 2),
      );
      await study.editLocalFlashcard(
        reviewed.id,
        'Nova pergunta',
        'Nova resposta',
      );
      final edited = (await study.watchLocalSubjectCards(original.id).first)
          .singleWhere((row) => row.id == reviewed.id);
      expect(edited.question, 'Nova pergunta');
      expect(edited.subjectId, original.id);
      expect(
        edited.lastReviewed,
        DateTime(2026, 11, 26, 12).millisecondsSinceEpoch,
      );
      expect(
        (await study.getStudyStatsStream().first).progress,
        beforeEdit.progress,
      );
      await study.removeLocalFlashcard(due.id);
      await study.removeLocalFlashcard(due.id);
      expect(
        (await study.getSubjectsStream().first)
            .singleWhere((row) => row.id == original.id)
            .cardsToReview,
        0,
      );
      expect((await study.getStudyStatsStream().first).reviewQueue, 0);
      await study.removeSubject(original.id);
      expect(await study.watchLocalSubjectCards(original.id).first, isEmpty);
      expect(await db.select(db.syncQueueTable).get(), isEmpty);
    },
  );

  test(
    'injected Premium plan enforces 30 per module and a downgrade preserves existing data',
    () async {
      var plan = PlanLimits.premium;
      final premium = AppDatabase.localForTesting(
        identity: identity,
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => plan,
      );
      addTearDown(premium.close);
      final premiumHabits = HabitsRepository.local(premium);
      final premiumGoals = GoalRepository.local(premium);
      final premiumStudy = StudyRepository.local(premium);
      final health = HealthRepository.local(premium);
      final finance = FinanceRepository.local(premium);
      final day = DateTime(2026, 11, 26);
      for (var index = 0; index < 30; index++) {
        await premiumHabits.addHabit('Hábito $index');
        await premiumGoals.createGoal('Meta $index', 'DIÁRIA', 10);
        await premiumStudy.createSubject('Disciplina $index');
        await health.addMedication('Medicamento $index', day, null);
      }
      final rejectedQuota = throwsA(isA<PlanQuotaExceeded>());
      await expectLater(premiumHabits.addHabit('Limite'), rejectedQuota);
      await expectLater(
        premiumGoals.createGoal('Limite', 'DIÁRIA', 10),
        rejectedQuota,
      );
      await expectLater(premiumStudy.createSubject('Limite'), rejectedQuota);
      await expectLater(
        health.addMedication('Limite', day, null),
        rejectedQuota,
      );
      for (var index = 0; index < 11; index++) {
        await finance.addLocalExpense(
          title: 'Despesa $index',
          amount: 1,
          category: 'Alimentação',
        );
      }
      plan = PlanLimits.free;
      await expectLater(
        finance.addLocalExpense(
          title: 'Limite',
          amount: 1,
          category: 'Alimentação',
        ),
        rejectedQuota,
      );
      final habit = (await premiumHabits.getHabitsStream().first).first;
      await premiumHabits.editLocalHabit(habit.id, 'Atualizado após downgrade');
      expect(await premiumHabits.getHabitsStream().first, hasLength(30));
      expect(await premium.select(premium.transactions).get(), hasLength(11));
    },
  );
}
