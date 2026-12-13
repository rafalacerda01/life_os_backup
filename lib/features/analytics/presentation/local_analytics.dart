import 'package:flutter/material.dart';
import 'package:life_os/features/home/presentation/screens/daily_score_panel.dart';
import 'package:life_os/features/home/presentation/providers/local_daily_score.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/features/habits/data/models/habit_model.dart';
import 'package:life_os/features/habits/presentation/providers/habits_provider.dart';
import 'package:life_os/features/health/data/models/health_model.dart';
import 'package:life_os/features/health/presentation/providers/health_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:life_os/features/tasks/data/models/task_model.dart';

typedef LocalAnalyticsSummary = ({
  int tasks,
  int completedTasks,
  int habitDays,
  int possibleHabitDays,
  bool hasFinanceEntries,
  Map<DateTime, int> habitCompletionsByDay,
  FinanceSummary finance,
  int waterMl,
  int waterGoalMl,
});

LocalAnalyticsSummary summarizeLocalAnalytics({
  required Iterable<TaskModel> tasks,
  required Iterable<HabitModel> habits,
  required Iterable<Transaction> transactions,
  required HealthModel health,
  required int waterGoalMl,
  required DateTime now,
}) {
  final local = now.toLocal();
  final format = DateFormat('yyyy-MM-dd');
  final days = {
    for (var offset = 6; offset >= 0; offset--)
      DateTime(local.year, local.month, local.day - offset): 0,
  };
  final dateIndex = {for (final day in days.keys) format.format(day): day};
  for (final habit in habits) {
    for (final recorded in habit.completedDates.toSet()) {
      final day = dateIndex[recorded];
      if (day != null) days.update(day, (count) => count + 1);
    }
  }
  return (
    tasks: tasks.length,
    completedTasks: tasks.where((task) => task.isCompleted).length,
    habitDays: days.values.fold(0, (sum, count) => sum + count),
    possibleHabitDays: habits.length * days.length,
    habitCompletionsByDay: Map.unmodifiable(days),
    finance: calculateFinanceSummary(transactions),
    hasFinanceEntries: transactions.isNotEmpty,
    waterMl: health.waterIntakeMl,
    waterGoalMl: waterGoalMl,
  );
}

final localAnalyticsProvider = Provider<AsyncValue<LocalAnalyticsSummary>>((
  ref,
) {
  final tasks = ref.watch(tasksStreamProvider);
  final habits = ref.watch(habitsStreamProvider);
  final transactions = ref.watch(financeStreamProvider);
  final health = ref.watch(healthStreamProvider);
  final goal = ref.watch(localWaterGoalProvider);
  final values = <AsyncValue<Object?>>[
    tasks,
    habits,
    transactions,
    health,
    goal,
  ];
  for (final value in values) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
  }
  if (values.any((value) => !value.hasValue)) return const AsyncLoading();
  try {
    return AsyncData(
      summarizeLocalAnalytics(
        tasks: tasks.requireValue,
        habits: habits.requireValue,
        transactions: transactions.requireValue,
        health: health.requireValue,
        waterGoalMl: goal.requireValue,
        now: ref.watch(localActivityDayProvider),
      ),
    );
  } catch (error, stack) {
    return AsyncError(error, stack);
  }
});

class LocalAnalyticsScreen extends ConsumerWidget {
  const LocalAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(localAnalyticsProvider);
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Scaffold(
      appBar: AppBar(title: const Text('Análises')),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => LifeStatus(
          icon: Icons.insights_outlined,
          message: 'Não foi possível carregar suas análises locais.',
          onRetry: () {
            ref.invalidate(tasksStreamProvider);
            ref.invalidate(habitsStreamProvider);
            ref.invalidate(financeStreamProvider);
            ref.invalidate(healthStreamProvider);
            ref.invalidate(localWaterGoalProvider);
          },
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const DailyScorePanel(),
            const SizedBox(height: 18),
            const LifeSectionTitle('Seus registros'),
            const SizedBox(height: 10),
            _Metric(
              icon: Icons.checklist_rounded,
              label: 'Tarefas concluídas',
              value: data.tasks == 0
                  ? 'Nenhuma tarefa cadastrada'
                  : '${data.completedTasks} de ${data.tasks} cadastradas',
              progress: _ratio(data.completedTasks, data.tasks),
            ),
            _Metric(
              icon: Icons.repeat_rounded,
              label: 'Hábitos nos últimos sete dias',
              value: data.possibleHabitDays == 0
                  ? 'Nenhum hábito cadastrado'
                  : '${data.habitDays} conclusões registradas',
            ),
            _Metric(
              icon: Icons.water_drop_outlined,
              label: 'Hidratação de hoje',
              value: '${data.waterMl} ml de ${data.waterGoalMl} ml',
              progress: _ratio(data.waterMl, data.waterGoalMl),
            ),
            if (data.habitDays > 0) _HabitWeek(data.habitCompletionsByDay),
            const SizedBox(height: 12),
            const LifeSectionTitle('Finanças'),
            const SizedBox(height: 10),
            _Metric(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Saldo dos lançamentos',
              value: data.hasFinanceEntries
                  ? currency.format(data.finance.balance)
                  : 'Nenhum lançamento registrado',
            ),
          ],
        ),
      ),
    );
  }

  static double? _ratio(int value, int total) =>
      total > 0 ? (value / total).clamp(0.0, 1.0) : null;
}

class _HabitWeek extends StatelessWidget {
  const _HabitWeek(this.completions);
  final Map<DateTime, int> completions;

  @override
  Widget build(BuildContext context) {
    final peak = completions.values.reduce((a, b) => a > b ? a : b);
    final l10n = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LifePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LifeSectionTitle('Conclusões por dia'),
            const SizedBox(height: 10),
            for (final day in completions.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(DateFormat('dd/MM').format(day.key)),
                    ),
                    Expanded(
                      flex: 4,
                      child: Semantics(
                        label:
                            '${l10n.formatFullDate(day.key)}: ${day.value} conclusões',
                        child: ExcludeSemantics(
                          child: LinearProgressIndicator(
                            value: day.value / peak,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${day.value}'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
    this.progress,
  });
  final IconData icon;
  final String label;
  final String value;
  final double? progress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: LifePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LifeIcon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (progress case final fraction?) ...[
            const SizedBox(height: 10),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 5,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
