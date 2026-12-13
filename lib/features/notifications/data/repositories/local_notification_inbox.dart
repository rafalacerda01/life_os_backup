import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/services/notification_preferences.dart';
import 'package:life_os/features/notifications/domain/models/notification_model.dart';
import 'package:life_os/features/notifications/domain/models/notification_occurrence.dart';
import 'package:life_os/features/notifications/domain/services/notification_module_reconciler.dart';

class LocalNotificationInbox implements NotificationDerivationStore {
  LocalNotificationInbox(this._db) {
    if (!_db.isLocalOnly) {
      throw ArgumentError('LOCAL_PROFILE_DATABASE_REQUIRED');
    }
  }

  final AppDatabase _db;

  Future<void> reconcile({DateTime? today, bool includeCommitments = false}) =>
      _reconcile(this, today, includeCommitments: includeCommitments);

  Future<List<NotificationModel>> reconcileWithCommitments(
    DateTime today,
  ) async {
    final projection = _CommitmentProjection(this);
    await _reconcile(projection, today, includeCommitments: true);
    return List.unmodifiable(projection.commitments);
  }

  Future<void> _reconcile(
    NotificationDerivationStore store,
    DateTime? today, {
    required bool includeCommitments,
  }) => _db.transaction(
    () => const NotificationModuleReconciler(propagateErrors: true).sync(
      repository: store,
      db: _db,
      preferences: const NotificationPreferences.enabled(),
      today: today,
      includeLocalCommitments: includeCommitments,
    ),
  );

  Stream<List<NotificationModel>> watch() => _db.notificationDao
      .watchAllNotifications()
      .map((rows) => rows.map(NotificationModel.fromDrift).toList());

  @override
  Future<List<NotificationModel>> getLocalNotifications() async =>
      (await _db.notificationDao.getAllNotifications())
          .map(NotificationModel.fromDrift)
          .toList();

  @override
  Future<void> saveLocalNotification(NotificationModel notification) async {
    await _db.notificationDao.upsertPreservingState(
      NotificationModel.toCompanion(notification),
    );
  }

  @override
  Future<void> deleteDerivedNotification(String id) =>
      _db.notificationDao.deleteNotification(id);

  Future<void> markAsRead(NotificationModel card) =>
      _actOnCurrent(card, () => _db.notificationDao.markAsRead(card.id));

  Future<void> markAsCompleted(NotificationModel card) =>
      _actOnCurrent(card, () => _db.notificationDao.markAsCompleted(card.id));

  Future<void> dismiss(NotificationModel card) => _actOnCurrent(
    card,
    () => _db.notificationDao.dismissNotification(card.id, _db.identity!.uid),
  );

  /// Dismisses only the read occurrences shown at confirmation.
  Future<int> dismissRead(Iterable<NotificationModel> snapshot) {
    final read = snapshot.where((card) => card.isRead).toList(growable: false);
    return _db.transaction(() async {
      var dismissed = 0;
      for (final card in read) {
        final key = NotificationOccurrence.key(
          id: card.id,
          moduleType: card.moduleType,
          dueDate: card.dueDate,
        );
        final current = await _db.notificationDao.getNotificationById(card.id);
        if (key == null ||
            current == null ||
            !current.isRead ||
            current.occurrenceKey != key) {
          continue;
        }
        await _db.notificationDao.dismissNotification(
          card.id,
          _db.identity!.uid,
        );
        dismissed++;
      }
      return dismissed;
    }, admission: _db.localMutations.capture(expectedUid: _db.identity!.uid));
  }

  Future<void> _actOnCurrent(
    NotificationModel card,
    Future<void> Function() action,
  ) => _db.transaction(() async {
    final expected = NotificationOccurrence.key(
      id: card.id,
      moduleType: card.moduleType,
      dueDate: card.dueDate,
    );
    final row = await _db.notificationDao.getNotificationById(card.id);
    if (expected == null || row?.occurrenceKey != expected) {
      throw StateError('LOCAL_NOTIFICATION_OCCURRENCE_CHANGED');
    }
    await action();
  });
}

/// The module observation precedes the persisted read/dismiss state of its notice.
class _CommitmentProjection implements NotificationDerivationStore {
  _CommitmentProjection(this.inbox);
  final LocalNotificationInbox inbox;
  final commitments = <NotificationModel>[];

  @override
  Future<List<NotificationModel>> getLocalNotifications() =>
      inbox.getLocalNotifications();

  @override
  Future<void> saveLocalNotification(NotificationModel notification) {
    if (NotificationOccurrence.isCommitment(
      notification.moduleType,
      notification.id,
    )) {
      commitments.add(notification);
    }
    return inbox.saveLocalNotification(notification);
  }

  @override
  Future<void> deleteDerivedNotification(String id) =>
      inbox.deleteDerivedNotification(id);
}
