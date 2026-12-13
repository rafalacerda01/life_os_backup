import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/features/home/presentation/providers/local_daily_score.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/dashboard/data/models/dashboard_model.dart';
import 'package:life_os/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/features/study/presentation/providers/study_provider.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';

enum DashboardLoadState { loading, ready, unavailable }

DashboardLoadState classifyDashboardLoadState(
  Iterable<AsyncValue<dynamic>> sources,
) {
  if (sources.any((source) => source.hasError && !source.hasValue)) {
    return DashboardLoadState.unavailable;
  }
  if (sources.any((source) => source.isLoading && !source.hasValue)) {
    return DashboardLoadState.loading;
  }
  return DashboardLoadState.ready;
}

// --- INJEÇÃO DO REPOSITÓRIO ---
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

final dashboardLoadStateProvider = Provider<DashboardLoadState>((ref) {
  return classifyDashboardLoadState([
    ref.watch(financeStreamProvider),
    ref.watch(studyStreamProvider),
    ref.watch(healthStreamProvider),
    ref.watch(tasksStreamProvider),
    ref.watch(medicationsStreamProvider),
    if (ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst)
      ref.watch(localWaterGoalProvider),
  ]);
});

// --- PROVIDER DE ESTADO ---
final dashboardStateProvider = Provider<DashboardModel>((ref) {
  // 1. Observa os providers de stream
  final financeAsync = ref.watch(financeStreamProvider);
  final studyAsync = ref.watch(studyStreamProvider);
  final healthAsync = ref.watch(healthStreamProvider);
  final tasksAsync = ref.watch(tasksStreamProvider);
  final medicationsAsync = ref.watch(medicationsStreamProvider);
  final waterGoal =
      ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst
      ? ref.watch(localWaterGoalProvider).value
      : null;

  // 2. Extração segura de dados
  final transactions = financeAsync.value ?? [];
  final studyData = studyAsync.value;
  final healthData = healthAsync.value;
  final taskList = tasksAsync.value ?? [];
  final now = ref.watch(healthDayClockProvider)();
  final medicationsList = (medicationsAsync.value ?? [])
      .where((medication) => isMedicationActiveAt(medication, now))
      .toList();

  // 3. Delega o processamento pesado para o Repositório
  return ref
      .watch(dashboardRepositoryProvider)
      .generateDashboard(
        transactions: transactions,
        studyData: studyData,
        healthData: healthData,
        taskList: taskList,
        medicationsList: medicationsList,
        waterGoalMl: waterGoal ?? 3000,
        dailyScore:
            ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst
            ? ref.watch(localDailyScoreProvider).value ??
                  (tasks: 0, completedTasks: 0, habits: 0, completedHabits: 0)
            : null,
      );
});
