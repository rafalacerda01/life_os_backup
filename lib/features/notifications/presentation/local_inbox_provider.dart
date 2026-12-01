import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/features/notifications/data/repositories/local_notification_inbox.dart';
import 'package:life_os/features/notifications/domain/models/notification_model.dart';
import 'package:life_os/features/notifications/domain/models/notification_occurrence.dart';

final localInboxClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

typedef _Calendar = ({DateTime day, Duration offset});

final localInboxDayProvider = Provider.autoDispose<DateTime>((ref) {
  final clock = ref.watch(localInboxClockProvider);
  _Calendar calendar() {
    final now = clock().toLocal();
    return (
      day: DateTime(now.year, now.month, now.day),
      offset: now.timeZoneOffset,
    );
  }

  final initial = calendar();
  void check() {
    if (calendar() != initial) ref.invalidateSelf();
  }

  final lifecycle = AppLifecycleListener(onResume: check);
  final timer = Timer.periodic(const Duration(minutes: 1), (_) {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed)
      check();
  });
  ref.onDispose(lifecycle.dispose);
  ref.onDispose(timer.cancel);
  return initial.day;
});

final localInboxProvider = Provider.autoDispose<LocalNotificationInbox>(
  (ref) => LocalNotificationInbox(ref.watch(databaseProvider)),
);

final localCommitmentsProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
      final day = ref.watch(localInboxDayProvider);
      final db = ref.watch(databaseProvider);
      final inbox = ref.watch(localInboxProvider);
      return db
          .customSelect(
            'SELECT 1',
            readsFrom: {
              db.subjects,
              db.flashcards,
              db.taskTable,
              db.habits,
              db.medications,
            },
          )
          .watch()
          .asyncMap((_) => inbox.reconcileWithCommitments(day));
    });

String? localNotificationRoute(NotificationModel card) {
  if (NotificationOccurrence.key(
        id: card.id,
        moduleType: card.moduleType,
        dueDate: card.dueDate,
      ) ==
      null) {
    return null;
  }
  return switch ((card.moduleType, card.route)) {
    ('studies', '/study') => '/study',
    ('tasks', '/tasks') => '/tasks',
    ('health', '/health') => '/health',
    ('habits', '/habits') => '/habits',
    _ => null,
  };
}

final localNotificationCardsProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) async* {
      final inbox = ref.watch(localInboxProvider);
      final refresh = ref.watch(localCommitmentsProvider);
      if (refresh case AsyncError(:final error, :final stackTrace)) {
        Error.throwWithStackTrace(error, stackTrace);
      }
      if (refresh.isLoading) await ref.watch(localCommitmentsProvider.future);
      yield* inbox.watch().map(
        (rows) => rows
            .where((card) => localNotificationRoute(card) != null)
            .toList(growable: false),
      );
    });

void refreshLocalNotifications(WidgetRef ref) =>
    ref.invalidate(localCommitmentsProvider);

final localUnreadNotificationsProvider = Provider.autoDispose<int>((ref) {
  final cards = ref.watch(localNotificationCardsProvider).asData?.value;
  return cards?.where((card) => !card.isRead).length ?? 0;
});
