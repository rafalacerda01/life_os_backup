import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/notifications/domain/models/notification_model.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';

class LocalNotificationCenterScreen extends ConsumerStatefulWidget {
  const LocalNotificationCenterScreen({super.key});

  @override
  ConsumerState<LocalNotificationCenterScreen> createState() =>
      _LocalNotificationCenterState();
}

class _LocalNotificationCenterState
    extends ConsumerState<LocalNotificationCenterScreen> {
  bool _commitments = false;
  bool _clearing = false;

  Future<void> _clearRead(List<NotificationModel> cards) async {
    setState(() => _clearing = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Limpar lidas?'),
          content: const Text(
            'Dispensar os avisos lidos da central. Seus compromissos e lembretes continuam ativos.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Limpar lidas'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      final count = await ref.read(localInboxProvider).dismissRead(cards);
      if (mounted)
        _notify(switch (count) {
          0 => 'Nenhum aviso lido para limpar.',
          1 => 'Um aviso lido foi dispensado.',
          _ => '$count avisos lidos foram dispensados.',
        });
    } catch (_) {
      if (mounted) _notify('Não foi possível limpar os avisos lidos.');
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  void _notify(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final notices = ref.watch(localNotificationCardsProvider);
    final commitments = ref.watch(localCommitmentsProvider);
    final unread = ref.watch(localUnreadNotificationsProvider);
    final cards = _commitments ? commitments : notices;
    final today = ref.watch(localInboxDayProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Central de Notificações'),
        actions: [
          IconButton(
            onPressed: cards.isLoading
                ? null
                : () => refreshLocalNotifications(ref),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Atualizar notificações',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text(switch (unread) {
                      0 => 'Avisos',
                      1 => 'Avisos (1 não lido)',
                      _ => 'Avisos ($unread não lidos)',
                    }),
                    selected: !_commitments,
                    onSelected: (_) => setState(() => _commitments = false),
                  ),
                  ChoiceChip(
                    label: const Text('Compromissos'),
                    selected: _commitments,
                    onSelected: (_) => setState(() => _commitments = true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                _commitments
                    ? 'Acompanhe o que está previsto ou ainda precisa de atenção.'
                    : 'Leia ou dispense avisos. Os compromissos continuam disponíveis na outra aba.',
              ),
            ),
            Expanded(
              child: cards.when(
                skipLoadingOnRefresh: false,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => LifeStatus(
                  icon: Icons.notifications_off_outlined,
                  message: 'Não foi possível carregar as notificações.',
                  onRetry: () => refreshLocalNotifications(ref),
                ),
                data: (rows) {
                  if (rows.isEmpty) {
                    return LifeStatus(
                      icon: _commitments
                          ? Icons.event_available_outlined
                          : Icons.notifications_none_rounded,
                      message: _commitments
                          ? 'Nenhum compromisso no momento.'
                          : 'Nenhuma notificação no momento.',
                    );
                  }
                  final groups = <String, List<NotificationModel>>{
                    if (!_commitments) 'Não lidos': [],
                    if (!_commitments) 'Lidos': [],
                    if (_commitments) 'Hoje': [],
                    if (_commitments) 'Atrasados': [],
                    if (_commitments) 'Próximos dias': [],
                    if (_commitments) 'Concluídos': [],
                  };
                  for (final card in rows) {
                    final due = card.dueDate!.toLocal();
                    final day = DateTime(due.year, due.month, due.day);
                    final label = !_commitments
                        ? (card.isRead ? 'Lidos' : 'Não lidos')
                        : card.isCompleted
                        ? 'Concluídos'
                        : day.isBefore(today)
                        ? 'Atrasados'
                        : day == today
                        ? 'Hoje'
                        : 'Próximos dias';
                    groups[label]!.add(card);
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      for (final group in groups.entries)
                        if (group.value.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 8),
                            child: group.key == 'Lidos'
                                ? Wrap(
                                    spacing: 12,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      LifeSectionTitle(
                                        'Lidos (${group.value.length})',
                                      ),
                                      TextButton.icon(
                                        onPressed: _clearing
                                            ? null
                                            : () => _clearRead(group.value),
                                        icon: const Icon(
                                          Icons.done_all_rounded,
                                        ),
                                        label: const Text('Limpar lidas'),
                                      ),
                                    ],
                                  )
                                : LifeSectionTitle(group.key),
                          ),
                          for (final card in group.value)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _InboxCard(
                                key: ValueKey((card.id, card.dueDate)),
                                card: card,
                                commitment: _commitments,
                              ),
                            ),
                        ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Action { read, complete, dismiss }

class _InboxCard extends ConsumerWidget {
  const _InboxCard({required this.card, required this.commitment, super.key});
  final NotificationModel card;
  final bool commitment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(localInboxProvider);
    final route = localNotificationRoute(card);
    final icon = switch (card.moduleType) {
      'studies' => Icons.school_outlined,
      'tasks' => Icons.checklist_rounded,
      'habits' => Icons.repeat_rounded,
      _ => Icons.favorite_border_rounded,
    };
    final colors = Theme.of(context).colorScheme;
    final due = card.dueDate!.toLocal();
    final date = DateFormat('dd/MM').format(due);
    final unread = !commitment && !card.isRead;
    final isSourceTracked =
        card.moduleType == 'tasks' ||
        card.moduleType == 'habits' ||
        card.id == 'study_review_daily';

    Future<bool> run(Future<void> Function() action) async {
      try {
        await action();
        return true;
      } catch (_) {
        if (context.mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível atualizar a notificação.'),
            ),
          );
        return false;
      }
    }

    return LifePanel(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: LifeIcon(icon),
        title: Text(
          card.title,
          style: TextStyle(
            fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.description),
            const SizedBox(height: 4),
            Text(
              [
                date,
                if (commitment)
                  card.isCompleted ? 'Concluído' : 'Pendente'
                else if (unread)
                  'Não lida'
                else
                  'Lida',
              ].join(' · '),
              style: TextStyle(color: colors.secondary),
            ),
          ],
        ),
        onTap: route == null
            ? null
            : () async {
                if ((commitment ||
                        card.isRead ||
                        await run(() => inbox.markAsRead(card))) &&
                    context.mounted) {
                  await Navigator.of(context).pushNamed(route);
                }
              },
        trailing: commitment
            ? null
            : PopupMenuButton<_Action>(
                tooltip: 'Ações da notificação',
                itemBuilder: (_) => [
                  if (unread)
                    const PopupMenuItem(
                      value: _Action.read,
                      child: Text('Marcar como lida'),
                    ),
                  if (!card.isCompleted && !isSourceTracked)
                    const PopupMenuItem(
                      value: _Action.complete,
                      child: Text('Concluir aviso'),
                    ),
                  const PopupMenuItem(
                    value: _Action.dismiss,
                    child: Text('Dispensar'),
                  ),
                ],
                onSelected: (action) => run(
                  () => switch (action) {
                    _Action.read => inbox.markAsRead(card),
                    _Action.complete => inbox.markAsCompleted(card),
                    _Action.dismiss => inbox.dismiss(card),
                  },
                ),
              ),
      ),
    );
  }
}
