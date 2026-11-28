import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/services/firebase_auth_provider.dart';
import 'package:life_os/core/database/local_account_session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:life_os/core/database/app_database.dart' as local_db;
import 'package:life_os/core/database/database_provider.dart';
import 'package:drift/drift.dart';
import 'package:life_os/core/services/sync_manager_provider.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/premium/presentation/plan_limits_provider.dart';

import 'package:life_os/features/finance/domain/transaction_amount.dart';

part 'finance_provider.g.dart';

const financeOfficialCategories = <String>[
  'Alimentação',
  'Moradia',
  'Transporte',
  'Saúde',
  'Educação',
  'Lazer',
  'Assinaturas',
  'Compras',
  'Contas',
  'Investimentos',
  'Trabalho',
  'Outros',
];

const _financeSpecificCategories = <String>{
  'Alimentação',
  'Moradia',
  'Transporte',
  'Saúde',
  'Educação',
  'Lazer',
  'Assinaturas',
  'Compras',
  'Contas',
  'Investimentos',
  'Trabalho',
};

enum FinanceTypeFilter { all, income, expense }

class FinanceFilters {
  final FinanceTypeFilter type;
  final String? category;

  const FinanceFilters({this.type = FinanceTypeFilter.all, this.category});

  @override
  bool operator ==(Object other) {
    return other is FinanceFilters &&
        other.type == type &&
        other.category == category;
  }

  @override
  int get hashCode => Object.hash(type, category);
}

class FinanceSummary {
  final double income;
  final double expense;

  const FinanceSummary({required this.income, required this.expense});

  double get balance =>
      (transactionAmountInCents(income) - transactionAmountInCents(expense)) /
      100;
}

FinanceSummary calculateFinanceSummary(
  Iterable<local_db.Transaction> transactions,
) {
  final totals = totalTransactionsInCents(
    transactions.map((row) => (type: row.type, amount: row.amount)),
  );
  return FinanceSummary(
    income: totals.income / 100,
    expense: totals.expense / 100,
  );
}

List<local_db.Transaction> filterFinanceTransactions(
  Iterable<local_db.Transaction> transactions,
  FinanceFilters filters,
) {
  return transactions.where((transaction) {
    if (transaction.type != 'income' && transaction.type != 'expense') {
      return false;
    }

    final matchesType = switch (filters.type) {
      FinanceTypeFilter.all => true,
      FinanceTypeFilter.income => transaction.type == 'income',
      FinanceTypeFilter.expense => transaction.type == 'expense',
    };

    if (!matchesType) return false;

    final category = filters.category;
    if (category == null) return true;

    if (category == 'Outros') {
      return transaction.category == 'Outros' ||
          !_financeSpecificCategories.contains(transaction.category);
    }

    return transaction.category == category;
  }).toList();
}

List<local_db.Transaction> visibleFinanceTransactions({
  required Iterable<local_db.Transaction> transactions,
  required FinanceFilters filters,
  required int limit,
}) {
  return filterFinanceTransactions(transactions, filters).take(limit).toList();
}

// ============================================================================
// CONTROLE DE PAGINAÇÃO
// ============================================================================

@riverpod
class TransactionLimit extends _$TransactionLimit {
  @override
  int build() => 15;

  void increment(int amount) {
    state += amount;
  }

  void reset() {
    state = 15;
  }
}

// ============================================================================
// STREAM PRINCIPAL DE TRANSAÇÕES
// ============================================================================
//
// IMPORTANTE:
// Este provider NÃO depende do transactionLimitProvider.
//
// Isso mantém o stream do Drift estável durante a paginação.
// O banco continua observando as alterações normalmente,
// inclusive alterações offline e sincronização posterior.
//
// ============================================================================

Stream<List<local_db.Transaction>> _watchFinanceTransactions(
  local_db.AppDatabase db,
) =>
    (db.select(db.transactions)
          ..where((transaction) => transaction.isDeleted.equals(false))
          ..orderBy([(transaction) => OrderingTerm.desc(transaction.date)]))
        .watch();

final financeStreamProvider =
    StreamProvider.autoDispose<List<local_db.Transaction>>((ref) {
      return _watchFinanceTransactions(ref.watch(databaseProvider));
    });

typedef FinanceLedger = ({
  LocalDatabaseIdentity? owner,
  List<local_db.Transaction> transactions,
});

final localFinanceLedgerProvider = StreamProvider.autoDispose<FinanceLedger>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  final owner = db.identity;
  if (!db.isLocalOnly || owner == null) {
    throw StateError('LOCAL_PROFILE_SYNC_POLICY_REQUIRED');
  }
  return _watchFinanceTransactions(
    db,
  ).map((rows) => (owner: owner, transactions: rows));
});

final financeRepositoryProvider = Provider.autoDispose((ref) {
  final database = ref.watch(databaseProvider);
  if (database.isLocalOnly) return FinanceRepository.local(database);
  return FinanceRepository(
    database,
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
    ref.watch(syncManagerProvider),
    readTransactionLimit: () => ref.read(planLimitsProvider).transactions,
    sessionLease: ref.watch(localAccountSessionProvider).identity == null
        ? null
        : ref.read(localAccountSessionProvider.notifier).capture(),
  );
});
