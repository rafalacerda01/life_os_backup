import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/life_panel.dart';

import '../../domain/daily_score.dart';
import '../providers/local_daily_score.dart';

class DailyScorePanel extends ConsumerWidget {
  const DailyScorePanel({this.showProgress = true, super.key});
  final bool showProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final score = ref.watch(localDailyScoreProvider);
    return LifePanel(
      child: score.when(
        loading: () => const Text('Calculando a produtividade de hoje…'),
        error: (_, _) => const Text('Produtividade de hoje indisponível.'),
        data: (data) {
          final progress = data.fraction;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LifeSectionTitle('Produtividade de hoje'),
              const SizedBox(height: 8),
              if (progress == null)
                const Text('Nenhuma atividade prevista para hoje.')
              else if (showProgress) ...[
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  semanticsLabel: 'Produtividade de hoje',
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
              if (progress != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    Text('Tarefas: ${data.completedTasks} de ${data.tasks}'),
                    Text('Hábitos: ${data.completedHabits} de ${data.habits}'),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Tarefas com data de hoje e hábitos diários concluídos, divididos pelo total previsto para hoje.',
              ),
            ],
          );
        },
      ),
    );
  }
}
