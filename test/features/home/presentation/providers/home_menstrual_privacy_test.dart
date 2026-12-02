import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/features/habits/presentation/providers/habits_provider.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/home/presentation/providers/home_provider.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';
import 'package:life_os/features/study/presentation/providers/study_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'two local profiles differing only by Cycle have equal public projections',
    () async {
      final today = DateTime(2026, 12, 2, 12);
      const syntheticSymptom = 'MARCADOR_SINTETICO_PRIVADO_41';

      Future<Map<String, Object?>> project(
        String uid, {
        required bool withCycle,
      }) async {
        final database = AppDatabase.forUser(
          identity: LocalDatabaseIdentity(uid),
          executor: NativeDatabase.memory(),
          syncPolicy: DatabaseSyncPolicy.localOnly,
        );
        final scope = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(database),
            appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
            healthDayClockProvider.overrideWithValue(() => today),
            localInboxClockProvider.overrideWithValue(() => today),
          ],
        );
        try {
          await database
              .into(database.taskTable)
              .insert(
                TaskTableCompanion.insert(
                  id: 'synthetic-public-task',
                  title: 'Tarefa sintética',
                  priority: 'medium',
                  date: today,
                ),
              );
          final health = scope.read(healthRepositoryProvider);
          await health.addWater();
          await health.updateMood('Neutro');
          if (withCycle) {
            final cycle = CycleRepository(
              database,
              authenticate: () async => true,
              clock: () => today,
            );
            final access = (await cycle.openAccess(isCurrent: () => true))!;
            await cycle.activate(
              access,
              setup: (
                lastStart: '2026-11-21',
                usualCycleDays: 28,
                usualPeriodDays: 5,
                contraceptiveTracking: false,
              ),
            );
            await cycle.saveDay(
              access,
              '2026-12-02',
              flow: 'Leve',
              symptoms: syntheticSymptom,
              mood: 'Radiante',
              contraceptiveTaken: false,
            );
            final recorded = await cycle.watch(access).first;
            expect(recorded.configuration, isNotNull);
            expect(recorded.periods.single.startDay, '2026-11-21');
            expect(recorded.days.single.symptoms, syntheticSymptom);
          }
          scope.listen(homeStateProvider, (_, _) {});
          scope.listen(localNotificationCardsProvider, (_, _) {});
          scope.listen(localCommitmentsProvider, (_, _) {});
          await Future.wait([
            scope.read(financeStreamProvider.future),
            scope.read(studyStreamProvider.future),
            scope.read(healthStreamProvider.future),
            scope.read(tasksStreamProvider.future),
            scope.read(medicationsStreamProvider.future),
            scope.read(localWaterGoalProvider.future),
            scope.read(habitsStreamProvider.future),
            scope.read(subjectsStreamProvider.future),
          ]);
          final cards = await scope.read(localNotificationCardsProvider.future);
          final commitments = await scope.read(localCommitmentsProvider.future);
          expect(cards.map((card) => card.title), contains('Tarefa sintética'));
          expect(scope.read(localUnreadNotificationsProvider), greaterThan(0));
          final home = scope.read(homeStateProvider);
          expect(home.loadState, HomeLoadState.ready);
          expect(home.dashboard!.hasHealthData, isTrue);
          expect(home.dashboard!.mood, 'Neutro');
          expect(home.dashboard!.healthScore, greaterThan(0));
          expect(
            commitments.map((card) => card.title),
            contains('Tarefa sintética'),
          );
          return {
            'dashboard': home.dashboard!.toJson(),
            'overallScore': home.dashboard!.overallScore,
            'habits': (home.completedHabitsToday, home.totalHabits),
            'activeMedications': home.medicationCount,
            'nextExam': home.nextExam,
            'unread': scope.read(localUnreadNotificationsProvider),
            'notifications': [
              for (final card in cards)
                (
                  card.id,
                  card.title,
                  card.description,
                  card.moduleType,
                  card.route,
                ),
            ],
            'commitments': [
              for (final item in commitments)
                (
                  item.id,
                  item.title,
                  item.description,
                  item.moduleType,
                  item.route,
                ),
            ],
          };
        } finally {
          scope.dispose();
          await database.close();
        }
      }

      final empty = await project(
        'local-v1-608b9fe7-631e-4c6c-b4c5-51215632baab',
        withCycle: false,
      );
      final filled = await project(
        'local-v1-123e4567-e89b-42d3-a456-426614174000',
        withCycle: true,
      );
      expect(filled, equals(empty));
      expect(filled.toString(), isNot(contains(syntheticSymptom)));
    },
  );
}
