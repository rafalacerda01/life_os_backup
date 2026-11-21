import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/database/local_mutation_gate.dart';
import 'package:life_os/core/database/local_account_session.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/core/services/generational_read_policy.dart';
import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:life_os/core/database/app_database.dart' as local_db;
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/core/services/sync_manager.dart';
import 'package:life_os/core/utils/app_logger.dart'; // 🚀 Nosso Logger injetado
import 'package:life_os/features/finance/data/models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class _FinanceSessionChanged implements Exception {
  const _FinanceSessionChanged();
}

class _RemoteFinanceTransaction {
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime date;

  const _RemoteFinanceTransaction({
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });
}

final class FinanceTransactionEdit {
  const FinanceTransactionEdit._(
    this._admission,
    this.original,
    this.marketLinked,
  );

  final LocalMutationTicket _admission;
  final local_db.Transaction original;
  final bool marketLinked;
}

final class FinanceTransactionEditUnavailable implements Exception {
  const FinanceTransactionEditUnavailable();
}

final class FinanceMarketExpenseEditRestricted implements Exception {
  const FinanceMarketExpenseEditRestricted();
}

class FinanceRepository {
  final LocalAccountLease? sessionLease;
  Future<void> _verifyRemoteRead(String uid) => GenerationalReadPolicy.verify(
    identity: _db.identity,
    lease: sessionLease,
    auth: _auth,
    store: _firestore,
    expectedUid: uid,
  );
  void _requireReadSession(String uid) => GenerationalReadPolicy.requireCurrent(
    identity: _db.identity,
    lease: sessionLease,
    auth: _auth,
    expectedUid: uid,
  );

  static const double _maximumAmount = 1000000000;

  final local_db.AppDatabase _db;
  final FirebaseFirestore? _remoteFirestore;
  final FirebaseAuth? _remoteAuth;
  final SyncManager? _remoteSyncManager;
  final QuotaLimit Function()? _readTransactionLimit;
  FirebaseFirestore get _firestore =>
      _remoteFirestore ?? (throw const LocalRemoteSyncDisabled());
  FirebaseAuth get _auth =>
      _remoteAuth ?? (throw const LocalRemoteSyncDisabled());
  SyncManager get _syncManager =>
      _remoteSyncManager ?? (throw const LocalRemoteSyncDisabled());
  String? get _ownerUid =>
      _db.isLocalOnly ? _db.identity?.uid : _remoteAuth?.currentUser?.uid;

  FinanceRepository(
    this._db,
    FirebaseFirestore firestore,
    FirebaseAuth auth,
    SyncManager syncManager, {
    this.sessionLease,
    this._readTransactionLimit,
  }) : _remoteFirestore = firestore,
       _remoteAuth = auth,
       _remoteSyncManager = syncManager;

  FinanceRepository.local(this._db)
    : _remoteFirestore = null,
      _remoteAuth = null,
      _remoteSyncManager = null,
      _readTransactionLimit = null,
      sessionLease = null {
    if (!_db.isLocalOnly)
      throw ArgumentError('LOCAL_PROFILE_SYNC_POLICY_REQUIRED');
  }

  Future<void> _enforceTransactionQuota(QuotaLimit limit) async {
    if (limit.mode == QuotaMode.unlimited) return;
    final count = _db.transactions.id.count();
    final current =
        await (_db.selectOnly(_db.transactions)
              ..where(_db.transactions.isDeleted.equals(false))
              ..addColumns([count]))
            .map((row) => row.read(count) ?? 0)
            .getSingle();
    if (!const QuotaService().canCreate(limit: limit, currentCount: current)) {
      throw PlanQuotaExceeded(QuotaResource.transactions, limit.maximum);
    }
  }

  Future<void> addTransaction({
    required String title,
    required double amount,
    required String type,
    required String category,
  }) async {
    await _addTransaction(
      title: title,
      amount: amount,
      type: type,
      category: category,
    );
  }

  /// Uses the same validation and quota when a local purchase records an expense.
  Future<int> addLocalExpense({
    required String title,
    required double amount,
    required String category,
  }) async {
    if (!_db.isLocalOnly)
      throw StateError('LOCAL_PROFILE_SYNC_POLICY_REQUIRED');
    return (await _addTransaction(
      title: title,
      amount: amount,
      type: TransactionType.expense.name,
      category: category,
    ))!;
  }

  Future<int?> _addTransaction({
    required String title,
    required double amount,
    required String type,
    required String category,
  }) async {
    final fields = _validatedFields(title, amount, type, category);

    final ownerUid = _ownerUid;

    if (ownerUid == null) return null;

    // Capture the plan for this submission before entering the async writer.
    // Local-First stays Free until it has a verified entitlement authority.
    final limit = _db.isLocalOnly
        ? PlanLimits.free.transactions
        : (_readTransactionLimit?.call() ?? PlanLimits.free.transactions);

    try {
      final transactionType = TransactionType.values.byName(fields.type);

      final firestoreId = const Uuid().v4();

      final createdAt = DateTime.now();

      final localId = await _db.transactionWithSync(
        ownerUid: ownerUid,
        localOperation: () async {
          await _enforceTransactionQuota(limit);
          return _db
              .into(_db.transactions)
              .insert(
                local_db.TransactionsCompanion.insert(
                  firestoreId: Value(firestoreId),
                  title: fields.title,
                  amount: amount,
                  type: transactionType.name,
                  category: fields.category,
                  date: createdAt,
                ),
              );
        },
        collection: 'transactions',
        docId: firestoreId,
        operationType: 'create',
        payloadJson: jsonEncode({
          'title': fields.title,
          'amount': amount,
          'type': transactionType.name,
          'category': fields.category,
          'date': createdAt.toIso8601String(),
        }),
      );

      _schedulePendingFinanceSync();
      return localId;
    } on PlanQuotaExceeded {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.e('Erro ao inserir transação localmente', error, stackTrace);
      rethrow;
    }
  }

  Future<FinanceTransactionEdit> prepareLocalEdit({
    required LocalDatabaseIdentity owner,
    required local_db.Transaction original,
  }) {
    if (!_db.isLocalOnly || _db.identity != owner) {
      throw const LocalMutationUnavailable();
    }
    final admission = _db.localMutations.capture(expectedUid: owner.uid);
    return _db.transaction(
      () async {
        final current = await _readActiveTransaction(original.id);
        if (current != original)
          throw const FinanceTransactionEditUnavailable();
        return FinanceTransactionEdit._(
          admission,
          original,
          await _hasMarketReceipt(original.id),
        );
      },
      admission: admission,
      waitForReopen: false,
    );
  }

  Future<void> updateLocalTransaction(
    FinanceTransactionEdit edit, {
    required String title,
    required double amount,
    required String type,
    required String category,
  }) {
    if (!_db.isLocalOnly) throw const LocalMutationUnavailable();
    final fields = _validatedFields(title, amount, type, category);
    final original = edit.original;

    return _db.transaction(
      () async {
        if (await _readActiveTransaction(original.id) != original) {
          throw const FinanceTransactionEditUnavailable();
        }
        if ((fields.amount != original.amount ||
                fields.type != original.type) &&
            await _hasMarketReceipt(original.id)) {
          throw const FinanceMarketExpenseEditRestricted();
        }
        final changed =
            await (_db.update(
              _db.transactions,
            )..where((_) => _activeTransaction(original.id))).write(
              local_db.TransactionsCompanion(
                title: Value(fields.title),
                amount: Value(fields.amount),
                type: Value(fields.type),
                category: Value(fields.category),
              ),
            );
        if (changed != 1) throw const FinanceTransactionEditUnavailable();
      },
      admission: edit._admission,
      waitForReopen: false,
    );
  }

  Expression<bool> _activeTransaction(int id) =>
      _db.transactions.id.equals(id) & _db.transactions.isDeleted.equals(false);

  Future<local_db.Transaction?> _readActiveTransaction(int id) => (_db.select(
    _db.transactions,
  )..where((_) => _activeTransaction(id))).getSingleOrNull();

  Future<bool> _hasMarketReceipt(int id) async {
    final purchases = _db.marketPurchases;
    final linked =
        await (_db.selectOnly(purchases)
              ..addColumns([purchases.id])
              ..where(purchases.financeTransactionId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    return linked != null;
  }

  Future<void> deleteTransaction(int localId) async {
    final ownerUid = _ownerUid;

    if (ownerUid == null) {
      return;
    }

    try {
      final admission = _db.localMutations.capture(expectedUid: ownerUid);
      final transaction = await (_db.select(
        _db.transactions,
      )..where((table) => table.id.equals(localId))).getSingleOrNull();

      if (transaction == null) {
        return;
      }

      final firestoreId = transaction.firestoreId;

      if (firestoreId == null ||
          firestoreId.isEmpty ||
          firestoreId == 'pending' ||
          firestoreId == 'synced') {
        await _db.transaction(() async {
          await _deleteLocalTransaction(localId);
        }, admission: admission);

        return;
      }

      await _db.transactionWithSync(
        admission: admission,
        ownerUid: ownerUid,
        localOperation: () async {
          await _deleteLocalTransaction(localId);
        },
        collection: 'transactions',
        docId: firestoreId,
        operationType: 'delete',
        payloadJson: jsonEncode({'transactionId': firestoreId}),
      );

      _schedulePendingFinanceSync();
    } catch (error, stackTrace) {
      AppLogger.e('Erro ao excluir transação', error, stackTrace);
      rethrow;
    }
  }

  Future<void> syncTransactionsFromFirestore() async {
    if (_db.isLocalOnly) return;
    final expectedUid = _auth.currentUser?.uid.trim();

    if (expectedUid == null || expectedUid.isEmpty) return;

    try {
      final ticket = _db.localMutations.capture(expectedUid: expectedUid);
      await _verifyRemoteRead(expectedUid);
      final pullStartedAt = DateTime.now().millisecondsSinceEpoch;
      final queueDrained = await _syncManager.processPendingItems();
      if ((!queueDrained && _db.identity?.isBound != true) ||
          !_isCurrentUser(expectedUid))
        return;

      final snapshot = await _firestore
          .collection('users')
          .doc(expectedUid)
          .collection('transactions')
          .get(const GetOptions(source: Source.server));
      await _verifyRemoteRead(expectedUid);
      if (_db.identity?.generation != null &&
          !GenerationalReadPolicy.accepts(
            _db.identity,
            fromCache: snapshot.metadata.isFromCache,
            pendingWrites: snapshot.metadata.hasPendingWrites,
          ))
        throw StateError('GENERATIONAL_SNAPSHOT_UNCONFIRMED');
      _requireCurrentUser(expectedUid);

      final remoteDocIds = snapshot.docs.map((doc) => doc.id).toSet();

      await _db.transactionWithCommitGuard(
        admission: ticket,
        waitForReopen: false,
        validateBeforeCommit: () => _requireReadSession(expectedUid),
        () async {
          _requireCurrentUser(expectedUid);

          final authoritativeItems =
              await (_db.select(_db.syncQueueTable)..where(
                    (item) =>
                        item.ownerUid.equals(expectedUid) &
                        item.collection.equals('transactions') &
                        (item.status.equals(
                              local_db.SyncQueuePersistenceStatus.pending,
                            ) |
                            (item.status.equals(
                                  local_db.SyncQueuePersistenceStatus.succeeded,
                                ) &
                                item.createdAt.isBiggerOrEqualValue(
                                  pullStartedAt,
                                ))),
                  ))
                  .get();
          final protectedDocIds = authoritativeItems
              .map((item) => item.docId)
              .toSet();

          _requireCurrentUser(expectedUid);

          for (final doc in snapshot.docs) {
            _requireCurrentUser(expectedUid);
            if (protectedDocIds.contains(doc.id)) continue;

            final remote = _parseRemoteTransaction(doc.data());
            if (remote == null) {
              AppLogger.w('SYNC Finanças: documento remoto inválido ignorado.');
              continue;
            }

            final existing =
                await (_db.select(_db.transactions)
                      ..where((table) => table.firestoreId.equals(doc.id)))
                    .getSingleOrNull();

            _requireCurrentUser(expectedUid);

            if (existing == null) {
              await _db
                  .into(_db.transactions)
                  .insert(
                    local_db.TransactionsCompanion.insert(
                      firestoreId: Value(doc.id),
                      title: remote.title,
                      amount: remote.amount,
                      type: remote.type,
                      category: remote.category,
                      date: remote.date,
                    ),
                  );
            } else {
              await (_db.update(
                _db.transactions,
              )..where((table) => table.id.equals(existing.id))).write(
                local_db.TransactionsCompanion(
                  firestoreId: Value(doc.id),
                  title: Value(remote.title),
                  amount: Value(remote.amount),
                  type: Value(remote.type),
                  category: Value(remote.category),
                  date: Value(remote.date),
                  isDeleted: const Value(false),
                ),
              );
            }
          }

          _requireCurrentUser(expectedUid);
          final localTransactions = await _db.select(_db.transactions).get();

          for (final transaction in localTransactions) {
            _requireCurrentUser(expectedUid);
            final firestoreId = transaction.firestoreId;
            if (!_isRemoteFirestoreId(firestoreId) ||
                remoteDocIds.contains(firestoreId) ||
                protectedDocIds.contains(firestoreId)) {
              continue;
            }

            await (_db.delete(
              _db.transactions,
            )..where((table) => table.id.equals(transaction.id))).go();
          }

          _requireCurrentUser(expectedUid);
        },
      );
    } on _FinanceSessionChanged {
      return;
    } catch (_) {
      AppLogger.w('Não foi possível sincronizar as transações neste momento.');
    }
  }

  bool _isCurrentUser(String expectedUid) =>
      _auth.currentUser?.uid == expectedUid;

  void _requireCurrentUser(String expectedUid) {
    if (!_isCurrentUser(expectedUid)) {
      throw const _FinanceSessionChanged();
    }
  }

  bool _isRemoteFirestoreId(String? firestoreId) {
    final value = firestoreId?.trim();
    return value != null &&
        value.isNotEmpty &&
        value != 'pending' &&
        value != 'synced';
  }

  _RemoteFinanceTransaction? _parseRemoteTransaction(
    Map<String, dynamic> data,
  ) {
    final rawTitle = data['title'];
    final rawAmount = data['amount'];
    final rawType = data['type'];
    final rawCategory = data['category'];
    final rawDate = data['date'];

    if (rawTitle is! String ||
        rawAmount is! num ||
        rawType is! String ||
        rawCategory is! String) {
      return null;
    }

    final title = InputSanitizer.sanitize(rawTitle);
    final category = InputSanitizer.sanitize(rawCategory);
    final amount = rawAmount.toDouble();
    final date = switch (rawDate) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      String value => DateTime.tryParse(value),
      _ => null,
    };

    if (date == null ||
        rawType != TransactionType.income.name &&
            rawType != TransactionType.expense.name) {
      return null;
    }

    try {
      _validateTransaction(
        title: title,
        amount: amount,
        type: rawType,
        category: category,
      );
    } on ArgumentError {
      return null;
    }

    return _RemoteFinanceTransaction(
      title: title,
      amount: amount,
      type: rawType,
      category: category,
      date: date,
    );
  }

  Future<void> _deleteLocalTransaction(int localId) async {
    await (_db.delete(
      _db.transactions,
    )..where((table) => table.id.equals(localId))).go();
  }

  ({String title, double amount, String type, String category})
  _validatedFields(String title, double amount, String type, String category) {
    final fields = (
      title: InputSanitizer.sanitize(title),
      amount: amount,
      type: InputSanitizer.sanitize(type),
      category: InputSanitizer.sanitize(category),
    );
    _validateTransaction(
      title: fields.title,
      amount: fields.amount,
      type: fields.type,
      category: fields.category,
    );
    return fields;
  }

  void _validateTransaction({
    required String title,
    required double amount,
    required String type,
    required String category,
  }) {
    if (title.isEmpty || title.length > 200) {
      throw ArgumentError.value(title, 'title', 'Título inválido.');
    }

    if (category.isEmpty || category.length > 100) {
      throw ArgumentError.value(category, 'category', 'Categoria inválida.');
    }

    if (!amount.isFinite || amount <= 0 || amount > _maximumAmount) {
      throw ArgumentError.value(amount, 'amount', 'Valor inválido.');
    }

    if (type != TransactionType.income.name &&
        type != TransactionType.expense.name) {
      throw ArgumentError.value(type, 'type', 'Tipo inválido.');
    }
  }

  void _schedulePendingFinanceSync() {
    if (_db.isLocalOnly) return;
    unawaited(
      _syncManager.processPendingItems().catchError((error, stackTrace) {
        AppLogger.e(
          'Erro ao processar fila de sincronização financeira.',
          error,
          stackTrace,
        );
        return false;
      }),
    );
  }
}
