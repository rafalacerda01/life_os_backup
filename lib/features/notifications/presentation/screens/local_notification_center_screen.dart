import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/life_panel.dart';
import 'package:life_os/features/notifications/domain/models/notification_model.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';

class LocalNotificationCenterScreen extends ConsumerWidget {
  const LocalNotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(localNotificationCardsProvider);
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
      body: cards.when(
        skipLoadingOnRefresh: false,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => LifeStatus(
          icon: Icons.notifications_off_outlined,
          message: 'Não foi possível carregar as notificações.',
          onRetry: () => refreshLocalNotifications(ref),
        ),
        data: (rows) {
          if (rows.isEmpty) {
            return const LifeStatus(
              icon: Icons.notifications_none_rounded,
              message: 'Nenhuma notificação no momento.',
            );
          }
          final groups = <String, List<NotificationModel>>{
            'Hoje': [],
            'Atrasados': [],
            'Próximos dias': [],
            'Concluídos': [],
          };
          for (final card in rows) {
            final due = card.dueDate!.toLocal();
            final day = DateTime(due.year, due.month, due.day);
            final label = card.isCompleted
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
                    child: LifeSectionTitle(group.key),
                  ),
                  for (final card in group.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _InboxCard(
                        key: ValueKey((card.id, card.dueDate)),
                        card: card,
                      ),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}

enum _Action { read, complete, dismiss }

class _InboxCard extends ConsumerWidget {
  const _InboxCard({required this.card, super.key});
  final NotificationModel card;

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
    final unread = !card.isRead && !card.isCompleted;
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
                card.isCompleted ? 'Concluído' : 'Pendente',
                if (unread) 'Não lida',
              ].join(' · '),
              style: TextStyle(color: colors.secondary),
            ),
          ],
        ),
        onTap: route == null
            ? null
            : () async {
                if ((card.isRead || await run(() => inbox.markAsRead(card))) &&
                    context.mounted) {
                  await Navigator.of(context).pushNamed(route);
                }
              },
        trailing: PopupMenuButton<_Action>(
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
