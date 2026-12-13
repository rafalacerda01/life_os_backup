import 'package:life_os/core/theme/life_theme.dart';
import 'dart:async';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/services/emulator_account_runtime.dart';

import 'package:flutter/material.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/home/presentation/providers/local_daily_score.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/services/sync_manager_provider.dart';
import 'package:life_os/core/utils/app_logger.dart';
import 'package:life_os/features/habits/data/models/habit_model.dart';
import 'package:life_os/features/habits/presentation/providers/habits_provider.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_syncPendingThenHydrateHabits());
    });
  }

  Future<void> _syncPendingThenHydrateHabits() async {
    try {
      if (ref.read(databaseProvider).isLocalOnly) return;
      final queueDrained = await ref
          .read(syncManagerProvider)
          .processPendingItems();
      if (!mounted ||
          (!queueDrained && ref.read(emulatorAccountRuntimeProvider) == null))
        return;
      await ref.read(habitsRepositoryProvider).syncHabitsFromFirebaseToLocal();
    } catch (_) {
      AppLogger.w('Não foi possível sincronizar hábitos neste momento.');
    }
  }

  void _schedulePendingHabitSync() {
    if (!mounted || ref.read(databaseProvider).isLocalOnly) return;
    unawaited(
      ref.read(syncManagerProvider).processPendingItems().catchError((
        Object _,
      ) {
        AppLogger.w('Não foi possível sincronizar hábitos neste momento.');
        return false;
      }),
    );
  }

  void _showAddHabitDialog(
    BuildContext context,
    WidgetRef ref, {
    HabitModel? habit,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _AddHabitSheet(
        initialTitle: habit?.title,
        onSave: (title) async {
          final repository = ref.read(habitsRepositoryProvider);
          if (habit != null) {
            await repository.editLocalHabit(habit.id, title);
            if (sheetContext.mounted) Navigator.pop(sheetContext);
            return;
          }
          if (ref.read(appRuntimeModeProvider) == AppRuntimeMode.localFirst) {
            await repository.addHabit(title);
            if (sheetContext.mounted) Navigator.pop(sheetContext);
            return;
          }
          final habitsAsync = ref.read(habitsStreamProvider);

          if (!habitsAsync.hasValue) {
            if (sheetContext.mounted) {
              ScaffoldMessenger.of(sheetContext).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Não foi possível verificar seus hábitos agora. Tente novamente.',
                  ),
                ),
              );
            }
            return;
          }

          final habits = habitsAsync.requireValue;
          final limits = ref.read(planLimitsProvider);
          const quotaService = QuotaService();
          final canCreate = quotaService.canCreate(
            limit: limits.limitFor(QuotaResource.habits),
            currentCount: habits.length,
          );

          if (!canCreate) {
            final limit = limits.limitFor(QuotaResource.habits);
            final message = switch (limit.mode) {
              QuotaMode.disabled =>
                'Este recurso não está disponível no seu plano.',
              QuotaMode.limited =>
                'Você atingiu o limite de ${limit.maximum} hábitos do seu plano.',
              QuotaMode.unlimited => 'Você não possui limite de hábitos.',
              QuotaMode.notConfigured =>
                'O limite deste recurso ainda não está configurado.',
            };

            if (sheetContext.mounted) {
              ScaffoldMessenger.of(
                sheetContext,
              ).showSnackBar(SnackBar(content: Text(message)));
            }
            return;
          }

          try {
            await ref.read(habitsRepositoryProvider).addHabit(title);
          } on PlanQuotaExceeded catch (error) {
            if (sheetContext.mounted) {
              ScaffoldMessenger.of(
                sheetContext,
              ).showSnackBar(SnackBar(content: Text(error.toString())));
            }
            return;
          }
          _schedulePendingHabitSync();

          if (sheetContext.mounted) {
            Navigator.pop(sheetContext);
          }
        },
      ),
    );
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    WidgetRef ref,
    String habitId,
    String habitTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.life.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: context.life.danger),
            SizedBox(width: 10),
            Text(
              'Excluir hábito',
              style: TextStyle(
                color: context.life.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          "Deseja realmente excluir o hábito \"$habitTitle\"? Todo o histórico de progresso será perdido.",
          style: TextStyle(
            color: context.life.subtle(Colors.white70),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancelar",
              style: TextStyle(color: context.life.subtle(Colors.white54)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.life.danger,
              foregroundColor: context.life.text,
              elevation: 0,
            ),
            onPressed: () async {
              await ref
                  .read(habitsRepositoryProvider)
                  .deleteHabit(habitId, habitTitle);
              _schedulePendingHabitSync();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsStreamProvider);
    final localFirst =
        ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst;
    final now = localFirst
        ? ref.watch(localActivityDayProvider)
        : DateTime.now();
    final dateFormat = DateFormat('yyyy-MM-dd');
    final todayStr = dateFormat.format(now);
    final weekDays = List.generate(
      7,
      (index) =>
          DateTime(now.year, now.month, now.day - now.weekday + 1 + index),
    );
    final weekKeys = weekDays.map(dateFormat.format).toSet();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: context.life.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: context.life.accent,
        foregroundColor: context.life.onAction,
        elevation: 8,
        onPressed: () => _showAddHabitDialog(context, ref),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        child: habitsAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: context.life.accent),
          ),
          error: (_, _) => Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: context.life.danger,
                    size: 42,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Não foi possível carregar seus hábitos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.life.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Tente novamente em instantes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.life.subtle(Colors.white54),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          data: (habits) {
            // 🚀 Cálculo do Progresso de Hoje para o Banner Superior
            final totalHabits = habits.length;
            final completedTodayCount = habits
                .where((h) => h.completedDates.contains(todayStr))
                .length;
            final progressPercent = totalHabits > 0
                ? completedTodayCount / totalHabits
                : 0.0;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hábitos',
                    style: TextStyle(
                      color: context.life.text,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Construa consistência um dia de cada vez.',
                    style: TextStyle(
                      color: context.life.subtle(Colors.white54),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (totalHabits > 0)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.life.card,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: context.life.accent.withValues(alpha: 0.16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: context.life.accent.withValues(alpha: 0.05),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'HOJE',
                                  style: TextStyle(
                                    color: context.life.subtle(Colors.white54),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '$completedTodayCount de $totalHabits ${totalHabits == 1 ? 'hábito concluído' : 'hábitos concluídos'}',
                                  style: TextStyle(
                                    color: context.life.text,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progressPercent),
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => SizedBox(
                              width: 52,
                              height: 52,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: value,
                                    backgroundColor: context.life.text
                                        .withValues(alpha: .10),
                                    color: context.life.accent,
                                    strokeWidth: 5,
                                  ),
                                  Text(
                                    '${(progressPercent * 100).toInt()}%',
                                    style: TextStyle(
                                      color: context.life.text,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: totalHabits == 0
                        ? Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      color: context.life.accent.withValues(
                                        alpha: 0.10,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.repeat_rounded,
                                      color: context.life.accent,
                                      size: 34,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const LifeSectionTitle('Nenhum hábito ativo'),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Crie um hábito simples e acompanhe sua consistência diária.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: context.life.subtle(
                                        Colors.white54,
                                      ),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  ElevatedButton(
                                    onPressed: () =>
                                        _showAddHabitDialog(context, ref),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: context.life.accent,
                                      foregroundColor: context.life.onAction,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      'Criar primeiro hábito',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: habits.length,
                            itemBuilder: (context, index) {
                              final habit = habits[index];
                              final weekCount = habit.completedDates
                                  .toSet()
                                  .intersection(weekKeys)
                                  .length;
                              final isDoneToday = habit.completedDates.contains(
                                todayStr,
                              );

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: context.life.card,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: isDoneToday
                                        ? context.life.success.withValues(
                                            alpha: 0.20,
                                          )
                                        : context.life.text.withValues(
                                            alpha: 0.05,
                                          ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.16,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                habit.title,
                                                style: TextStyle(
                                                  color: context.life.text,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.25,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 4,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isDoneToday
                                                          ? context.life.success
                                                                .withValues(
                                                                  alpha: 0.12,
                                                                )
                                                          : context.life
                                                                .surface(
                                                                  const Color(
                                                                    0xFF0D1326,
                                                                  ),
                                                                ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      isDoneToday
                                                          ? 'Feito hoje'
                                                          : 'Pendente hoje',
                                                      style: TextStyle(
                                                        color: isDoneToday
                                                            ? context
                                                                  .life
                                                                  .success
                                                            : context.life
                                                                  .subtle(
                                                                    Colors
                                                                        .white54,
                                                                  ),
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .calendar_month_outlined,
                                                    color: context.life.subtle(
                                                      Colors.white38,
                                                    ),
                                                    size: 14,
                                                  ),
                                                  Text(
                                                    localFirst
                                                        ? '$weekCount de 7 dias na semana'
                                                        : '${habit.completedDates.length} ${habit.completedDates.length == 1 ? 'dia registrado' : 'dias registrados'}',
                                                    style: TextStyle(
                                                      color: context.life
                                                          .subtle(
                                                            Colors.white38,
                                                          ),
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Wrap(
                                          alignment: WrapAlignment.end,
                                          children: [
                                            Material(
                                              color: isDoneToday
                                                  ? context.life.accent
                                                        .withValues(alpha: 0.16)
                                                  : context.life.accent
                                                        .withValues(
                                                          alpha: 0.08,
                                                        ),
                                              borderRadius:
                                                  BorderRadius.circular(13),
                                              child: Semantics(
                                                button: true,
                                                toggled: isDoneToday,
                                                label: isDoneToday
                                                    ? 'Desmarcar conclusão de ${habit.title}'
                                                    : 'Concluir ${habit.title} hoje',
                                                child: InkWell(
                                                  key: ValueKey(
                                                    'habit-today-${habit.id}',
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(13),
                                                  onTap: () async {
                                                    await ref.read(
                                                      manualHabitTodayToggleProvider,
                                                    )(
                                                      habit.id,
                                                      habit.completedDates,
                                                      isDoneToday,
                                                    );
                                                    _schedulePendingHabitSync();
                                                  },
                                                  child: SizedBox(
                                                    width: 48,
                                                    height: 48,
                                                    child: Icon(
                                                      isDoneToday
                                                          ? Icons.check_rounded
                                                          : Icons.add_rounded,
                                                      color:
                                                          context.life.accent,
                                                      size: 20,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (localFirst)
                                              IconButton(
                                                key: ValueKey(
                                                  'habit-edit-${habit.id}',
                                                ),
                                                tooltip: 'Editar hábito',
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 20,
                                                ),
                                                onPressed: () =>
                                                    _showAddHabitDialog(
                                                      context,
                                                      ref,
                                                      habit: habit,
                                                    ),
                                              ),
                                            IconButton(
                                              key: ValueKey(
                                                'habit-delete-${habit.id}',
                                              ),
                                              tooltip: 'Excluir hábito',
                                              icon: Icon(
                                                Icons.delete_outline_rounded,
                                                color: context.life.danger,
                                                size: 20,
                                              ),
                                              onPressed: () =>
                                                  _showDeleteConfirmationDialog(
                                                    context,
                                                    ref,
                                                    habit.id,
                                                    habit.title,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: context.life.text.withValues(
                                        alpha: .10,
                                      ),
                                      height: 24,
                                    ),

                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      runSpacing: 5,
                                      children: weekDays.map((day) {
                                        final dayStr = DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(day);
                                        final isCompleted = habit.completedDates
                                            .contains(dayStr);
                                        final isDayToday = dayStr == todayStr;
                                        final dayLetter =
                                            DateFormat('E', 'pt_BR')
                                                .format(day)
                                                .substring(0, 1)
                                                .toUpperCase();

                                        return Semantics(
                                          toggled: isCompleted,
                                          label: DateFormat(
                                            'EEEE, d MMMM',
                                            'pt_BR',
                                          ).format(day),
                                          child: InkWell(
                                            key: ValueKey(
                                              'habit-day-${habit.id}-$dayStr',
                                            ),
                                            onTap: () async {
                                              await ref
                                                  .read(
                                                    habitsRepositoryProvider,
                                                  )
                                                  .toggleHabitDate(
                                                    habit.id,
                                                    dayStr,
                                                    habit.completedDates,
                                                  );
                                              _schedulePendingHabitSync();
                                            },
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                minWidth: 48,
                                                minHeight: 48,
                                              ),
                                              child: Column(
                                                children: [
                                                  ExcludeSemantics(
                                                    child: Text(
                                                      dayLetter,
                                                      style: TextStyle(
                                                        color: isDayToday
                                                            ? context
                                                                  .life
                                                                  .accent
                                                            : context.life
                                                                  .subtle(
                                                                    Colors
                                                                        .white38,
                                                                  ),
                                                        fontSize: 11,
                                                        fontWeight: isDayToday
                                                            ? FontWeight.w700
                                                            : FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  AnimatedContainer(
                                                    duration: reduceMotion
                                                        ? Duration.zero
                                                        : const Duration(
                                                            milliseconds: 200,
                                                          ),
                                                    width: 28,
                                                    height: 28,
                                                    decoration: BoxDecoration(
                                                      color: isCompleted
                                                          ? context.life.accent
                                                          : context
                                                                .life
                                                                .background,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      border: Border.all(
                                                        color: isDayToday
                                                            ? context
                                                                  .life
                                                                  .accent
                                                            : context.life.text
                                                                  .withValues(
                                                                    alpha: 0.08,
                                                                  ),
                                                        width: isDayToday
                                                            ? 1.5
                                                            : 1,
                                                      ),
                                                    ),
                                                    child: isCompleted
                                                        ? Icon(
                                                            Icons.check_rounded,
                                                            color: context
                                                                .life
                                                                .text,
                                                            size: 16,
                                                          )
                                                        : null,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AddHabitSheet extends StatefulWidget {
  final Future<void> Function(String title) onSave;
  final String? initialTitle;

  const _AddHabitSheet({required this.onSave, this.initialTitle});

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  late final _controller = TextEditingController(text: widget.initialTitle);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.life.surface(const Color(0xFF0A0F1E)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.life.text.withValues(alpha: .24),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: context.life.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.repeat_rounded,
                        color: context.life.accent,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.initialTitle == null
                                ? 'Novo hábito'
                                : 'Editar hábito',
                            style: TextStyle(
                              color: context.life.text,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Escolha um ritual simples para repetir.',
                            style: TextStyle(
                              color: context.life.subtle(Colors.white54),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Nome do hábito',
                  style: TextStyle(
                    color: context.life.subtle(Colors.white70),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(color: context.life.text),
                  decoration: InputDecoration(
                    labelText: 'Nome do hábito',
                    hintText: 'Ex.: Meditar 10 minutos',
                    error: _error == null
                        ? null
                        : Semantics(liveRegion: true, child: Text(_error!)),
                    hintStyle: TextStyle(
                      color: context.life.subtle(Colors.white38),
                    ),
                    filled: true,
                    fillColor: context.life.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: context.life.text.withValues(alpha: 0.06),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: context.life.accent),
                    ),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.life.accent,
                      foregroundColor: context.life.onAction,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.initialTitle == null
                          ? 'Criar hábito'
                          : 'Salvar hábito',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_controller.text);
    } on PlanQuotaExceeded catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } on ArgumentError catch (error) {
      if (mounted) setState(() => _error = error.message as String);
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível salvar o hábito.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
