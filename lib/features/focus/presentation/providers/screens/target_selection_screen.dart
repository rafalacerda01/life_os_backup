import 'package:life_os/core/theme/life_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/features/focus/presentation/providers/providers/focus_provider.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:life_os/features/study/presentation/providers/study_provider.dart';

class TargetSelectionScreen extends ConsumerWidget {
  const TargetSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksStreamProvider);
    final subjects = ref.watch(subjectsStreamProvider);

    return Scaffold(
      backgroundColor: context.life.background,
      appBar: AppBar(
        backgroundColor: context.life.card,
        title: Text(
          "O que vamos focar?",
          style: TextStyle(color: context.life.text),
        ),
        iconTheme: IconThemeData(color: context.life.text),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- SEÇÃO DE TAREFAS ---
          _buildSectionTitle(context, "Minhas Tarefas"),
          tasks.when(
            data: (list) => Column(
              children: list
                  .map(
                    (t) => _buildItem(
                      context,
                      ref,
                      t.id,
                      t.title,
                      FocusTargetType.task,
                      Icons.check_circle_outline,
                    ),
                  )
                  .toList(),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => const SizedBox(),
          ),

          const SizedBox(height: 30),

          // --- SEÇÃO DE MATÉRIAS DE ESTUDO ---
          _buildSectionTitle(context, "Matérias de Estudo"),
          subjects.when(
            data: (list) => Column(
              children: list
                  .map(
                    (s) => _buildItem(
                      context,
                      ref,
                      s.id,
                      s.title,
                      FocusTargetType.subject,
                      Icons.menu_book,
                    ),
                  )
                  .toList(),
            ),
            loading: () => const SizedBox(),
            error: (error, stack) => const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: context.life.subtle(Colors.white54),
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
    FocusTargetType targetType,
    IconData icon,
  ) {
    return Card(
      color: context.life.card,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Colors.purpleAccent),
        title: Text(title, style: TextStyle(color: context.life.text)),
        trailing: Icon(
          Icons.chevron_right,
          color: context.life.text.withValues(alpha: .24),
        ),
        onTap: () {
          ref.read(focusProvider.notifier).selectTarget(id, title, targetType);
          Navigator.pop(context); // Retorna ao timer
        },
      ),
    );
  }
}
