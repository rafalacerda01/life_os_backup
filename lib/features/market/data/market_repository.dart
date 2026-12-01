import 'package:drift/drift.dart';

import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/market/data/market_product_catalog.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

typedef MarketReceipt = ({MarketPurchase purchase, List<MarketItem> items});
typedef MarketMonth = ({DateTime month, int cents, int purchases});
typedef MarketMonthlyReport = ({
  List<MarketMonth> months,
  int purchases,
  int highestCents,
  int averageCents,
  double? changePercent,
});
typedef MarketShare = ({String name, List<MarketItem> items});

class MarketCatalog {
  MarketCatalog(this.lists, this.limits) : usableIds = _usable(lists, limits);

  final List<MarketList> lists;
  final PlanLimits limits;
  final Set<int> usableIds;

  bool get canChoose =>
      !limits.marketInsights &&
      lists.length > PlanLimits.free.marketLists.maximum!;

  static Set<int> _usable(List<MarketList> lists, PlanLimits limits) {
    final maximum = PlanLimits.free.marketLists.maximum!;
    if (limits.marketInsights || lists.length <= maximum) {
      return {for (final list in lists) list.id};
    }
    return lists
        .where((list) => list.usableOnFree)
        .take(maximum)
        .map((list) => list.id)
        .toSet();
  }
}

extension MarketItemPrice on MarketItem {
  int? get totalCents {
    final unitPrice = unitPriceCents;
    return unitPrice == null ? null : unitPrice * quantity;
  }
}

class MarketDuplicateItem implements Exception {
  const MarketDuplicateItem();
}

class MarketRepository {
  MarketRepository(this._db) : _finance = FinanceRepository.local(_db);

  final AppDatabase _db;
  final FinanceRepository _finance;
  static const maxTotalCents = 100000000000;
  static const defaultListId = 0;

  SimpleSelectStatement<$MarketListsTable, MarketList> _listsQuery() =>
      _db.select(_db.marketLists)
        ..orderBy([(list) => OrderingTerm.asc(list.id)]);

  Stream<MarketCatalog> watchCatalog() =>
      _listsQuery().watch().map((lists) => MarketCatalog(lists, _db.localPlan));

  Stream<List<MarketList>> watchLists() => _listsQuery().watch();

  Future<MarketCatalog> _catalog() async =>
      MarketCatalog(await _listsQuery().get(), _db.localPlan);

  void _enforce(QuotaResource resource, PlanLimits limits, int count) {
    final limit = limits.limitFor(resource);
    if (!const QuotaService().canCreate(limit: limit, currentCount: count)) {
      throw PlanQuotaExceeded(resource, limit.maximum);
    }
  }

  Future<int> createList(String name) {
    final cleanName = _cleanName(name);
    return _write(() async {
      final catalog = await _catalog();
      _enforce(QuotaResource.marketLists, catalog.limits, catalog.lists.length);
      return _db
          .into(_db.marketLists)
          .insert(
            MarketListsCompanion.insert(
              name: cleanName,
              usableOnFree: Value(
                catalog.lists.length < PlanLimits.free.marketLists.maximum!,
              ),
            ),
          );
    });
  }

  Future<void> chooseUsableLists(Set<int> ids) {
    final chosen = Set<int>.of(ids);
    return _write(() async {
      final catalog = await _catalog();
      if (!catalog.canChoose ||
          chosen.length > PlanLimits.free.marketLists.maximum! ||
          !catalog.lists.map((list) => list.id).toSet().containsAll(chosen)) {
        throw ArgumentError('Selecione até dez listas existentes.');
      }
      final table = _db.marketLists;
      await _db
          .update(table)
          .write(const MarketListsCompanion(usableOnFree: Value(false)));
      if (chosen.isNotEmpty) {
        await (_db.update(table)..where((list) => list.id.isIn(chosen))).write(
          const MarketListsCompanion(usableOnFree: Value(true)),
        );
      }
    });
  }

  Future<void> renameList(int id, String name) {
    final cleanName = _cleanName(name);
    return _write(() async {
      final catalog = await _catalog();
      _requireUsable(catalog, id);
      await (_db.update(_db.marketLists)..where((list) => list.id.equals(id)))
          .write(MarketListsCompanion(name: Value(cleanName)));
    });
  }

  Future<void> deleteList(int id) => _write(() async {
    final items = _db.marketItems;
    await (_db.delete(items)..where((item) => _activeIn(item, id))).go();
    // Archived lines remain part of their receipts after a list is deleted.
    await (_db.update(items)..where((item) => item.listId.equals(id))).write(
      const MarketItemsCompanion(listId: Value(null)),
    );
    final count = await (_db.delete(
      _db.marketLists,
    )..where((list) => list.id.equals(id))).go();
    if (count != 1) throw StateError('MARKET_LIST_UNAVAILABLE');
  });

  MarketList _requireUsable(MarketCatalog catalog, int id) {
    final list = catalog.lists.where((entry) => entry.id == id).firstOrNull;
    if (list == null) throw StateError('MARKET_LIST_UNAVAILABLE');
    if (!catalog.usableIds.contains(id)) throw const MarketListRestricted();
    return list;
  }

  Future<MarketShare> prepareShare(int id) => _write(() async {
    final list = _requireUsable(await _catalog(), id);
    return (name: list.name, items: await _listQuery(id).get());
  });

  Expression<bool> _activeIn($MarketItemsTable items, int listId) =>
      items.purchaseId.isNull() & items.listId.equals(listId);

  SimpleSelectStatement<$MarketItemsTable, MarketItem> _listQuery(int listId) =>
      _db.select(_db.marketItems)
        ..where((item) => _activeIn(item, listId))
        ..orderBy([
          (item) => OrderingTerm.asc(item.position),
          (item) => OrderingTerm.asc(item.id),
        ]);

  Stream<List<MarketItem>> watchList({int listId = 0}) =>
      _listQuery(listId).watch();

  void _requireInsights() {
    if (!_db.localPlan.marketInsights) throw const MarketInsightsRestricted();
  }

  Stream<List<MarketReceipt>> watchHistory() {
    _requireInsights();
    final purchases = _db.marketPurchases;
    final items = _db.marketItems;
    final query = _db.select(purchases).join([
      leftOuterJoin(items, items.purchaseId.equalsExp(purchases.id)),
    ])..orderBy([OrderingTerm.desc(purchases.id), OrderingTerm.asc(items.id)]);
    return query.watch().map((rows) {
      _requireInsights();
      final history = <MarketPurchase, List<MarketItem>>{};
      for (final row in rows) {
        final purchase = row.readTable(purchases);
        final purchasedItems = history.putIfAbsent(purchase, () => []);
        final item = row.readTableOrNull(items);
        if (item != null) purchasedItems.add(item);
      }
      return [
        for (final entry in history.entries)
          (purchase: entry.key, items: List.unmodifiable(entry.value)),
      ];
    });
  }

  Stream<MarketMonthlyReport> watchMonthlyReport(
    DateTime endMonth,
    int monthCount,
  ) {
    _requireInsights();
    if (monthCount < 2 || monthCount > 12)
      throw ArgumentError.value(monthCount);
    final local = endMonth.toLocal();
    final months = [
      for (var offset = 1 - monthCount; offset <= 0; offset++)
        DateTime(local.year, local.month + offset),
    ];
    final rows = List.filled(monthCount, '(?, ?, ?)').join(', ');
    return _db
        .customSelect(
          'WITH months (ordinal, starts, ends) AS (VALUES $rows) '
          'SELECT months.ordinal, COALESCE(SUM(p.total_cents), 0) AS cents, COUNT(p.id) AS records '
          'FROM months LEFT JOIN market_purchases p ON p.purchased_at >= months.starts '
          'AND p.purchased_at < months.ends GROUP BY months.ordinal ORDER BY months.ordinal',
          variables: [
            for (final (index, month) in months.indexed) ...[
              Variable(index),
              Variable(month.millisecondsSinceEpoch ~/ 1000),
              Variable(
                DateTime(month.year, month.month + 1).millisecondsSinceEpoch ~/
                    1000,
              ),
            ],
          ],
          readsFrom: {_db.marketPurchases},
        )
        .watch()
        .map((results) {
          _requireInsights();
          final totals = [
            for (final row in results)
              (
                month: months[row.read<int>('ordinal')],
                cents: row.read<int>('cents'),
                purchases: row.read<int>('records'),
              ),
          ];
          final previous = totals[totals.length - 2].cents;
          final current = totals.last.cents;
          return (
            months: totals,
            purchases: totals.fold(
              0,
              (total, month) => total + month.purchases,
            ),
            highestCents: totals.fold(
              0,
              (highest, month) => month.cents > highest ? month.cents : highest,
            ),
            averageCents:
                (totals.fold<int>(0, (total, month) => total + month.cents) /
                        monthCount)
                    .round(),
            changePercent: previous == 0
                ? null
                : (current - previous) * 100 / previous,
          );
        });
  }

  Future<void> addItem({
    required String name,
    required int quantity,
    int? unitPriceCents,
    int listId = 0,
    bool allowDuplicate = true,
  }) async {
    final input = _itemData(name, quantity, unitPriceCents);
    await _write(() async {
      final catalog = await _catalog();
      _requireUsable(catalog, listId);
      final items = _db.marketItems;
      if (!allowDuplicate) {
        final namesQuery = _db.selectOnly(items)
          ..addColumns([items.name])
          ..where(_activeIn(items, listId));
        final nameKey = marketNameKey(input.name.value);
        final names = await namesQuery
            .map((row) => row.read(items.name)!)
            .get();
        if (names.any((name) => marketNameKey(name) == nameKey)) {
          throw const MarketDuplicateItem();
        }
      }
      final count = items.id.count();
      final maxPosition = items.position.max();
      final summary =
          await (_db.selectOnly(items)
                ..addColumns([count, maxPosition])
                ..where(_activeIn(items, listId)))
              .getSingle();
      _enforce(
        QuotaResource.marketListItems,
        catalog.limits,
        summary.read(count)!,
      );
      final operationalCount =
          await (_db.selectOnly(items)
                ..addColumns([count])
                ..where(
                  items.purchaseId.isNull() &
                      items.listId.isIn(catalog.usableIds),
                ))
              .getSingle();
      _enforce(
        QuotaResource.marketItems,
        catalog.limits,
        operationalCount.read(count)!,
      );
      final last = summary.read(maxPosition) ?? 0;
      await _db
          .into(_db.marketItems)
          .insert(
            input.copyWith(listId: Value(listId), position: Value(last + 1)),
          );
    });
  }

  Future<void> editItem(
    int id, {
    required String name,
    required int quantity,
    int? unitPriceCents,
  }) => _updateActiveItem(id, _itemData(name, quantity, unitPriceCents));

  Future<void> setChecked(int id, bool checked) =>
      _updateActiveItem(id, MarketItemsCompanion(checked: Value(checked)));

  Future<void> removeItem(int id) => _write(() async {
    final removed = await (_db.delete(
      _db.marketItems,
    )..where((item) => item.id.equals(id) & item.purchaseId.isNull())).go();
    if (removed != 1) throw StateError('MARKET_ITEM_UNAVAILABLE');
  });

  Future<void> _updateActiveItem(
    int id,
    MarketItemsCompanion values,
  ) => _write(() async {
    final current =
        await (_db.select(_db.marketItems)
              ..where((item) => item.id.equals(id) & item.purchaseId.isNull()))
            .getSingleOrNull();
    final listId = current?.listId;
    if (listId == null) throw StateError('MARKET_ITEM_UNAVAILABLE');
    _requireUsable(await _catalog(), listId);
    final changed =
        await (_db.update(_db.marketItems)
              ..where((item) => item.id.equals(id) & item.purchaseId.isNull()))
            .write(values);
    if (changed != 1) throw StateError('MARKET_ITEM_UNAVAILABLE');
  });

  Future<void> reorder(int listId, List<int> orderedIds) {
    final ids = List<int>.of(orderedIds);
    return _write(() async {
      _requireUsable(await _catalog(), listId);
      final current = await _listQuery(listId).get();
      final idSet = ids.toSet();
      if (idSet.length != ids.length ||
          current.length != ids.length ||
          current.any((item) => !idSet.contains(item.id))) {
        throw StateError('MARKET_ORDER_CHANGED');
      }
      await _db.batch((batch) {
        for (final (index, id) in ids.indexed) {
          batch.update(
            _db.marketItems,
            MarketItemsCompanion(position: Value(index + 1)),
            where: (item) => item.id.equals(id) & _activeIn(item, listId),
          );
        }
      });
    });
  }

  String _cleanName(String name) {
    final clean = InputSanitizer.sanitize(name);
    if (clean.isEmpty || clean.length > 120)
      throw ArgumentError('Informe um nome válido.');
    return clean;
  }

  MarketItemsCompanion _itemData(
    String name,
    int quantity,
    int? unitPriceCents,
  ) {
    if (quantity < 1 ||
        quantity > 999 ||
        (unitPriceCents != null &&
            (unitPriceCents < 0 ||
                unitPriceCents > maxTotalCents ~/ quantity))) {
      throw ArgumentError('Quantidade ou preço inválido.');
    }
    return MarketItemsCompanion.insert(
      name: _cleanName(name),
      quantity: quantity,
      unitPriceCents: Value(unitPriceCents),
    );
  }

  Future<int> checkout({
    required int totalCents,
    required bool recordExpense,
    int listId = 0,
    List<MarketItem>? expectedItems,
  }) {
    if (totalCents < 1 || totalCents > maxTotalCents) {
      throw ArgumentError('Total da compra inválido.');
    }
    final expected = expectedItems == null
        ? null
        : {for (final item in expectedItems) item.id: item};
    return _write(() async {
      _requireUsable(await _catalog(), listId);
      final selected =
          await (_db.select(_db.marketItems)..where(
                (item) => _activeIn(item, listId) & item.checked.equals(true),
              ))
              .get();
      if (selected.isEmpty) throw StateError('MARKET_CHECKOUT_EMPTY');
      if (expected != null &&
          (expected.length != selected.length ||
              selected.any((item) => item != expected[item.id]))) {
        throw StateError('MARKET_CHECKOUT_CHANGED');
      }

      final expenseId = recordExpense
          ? await _finance.addLocalExpense(
              title: 'Compra de mercado',
              amount: totalCents / 100,
              category: 'Alimentação',
            )
          : null;
      final purchaseId = await _db
          .into(_db.marketPurchases)
          .insert(
            MarketPurchasesCompanion.insert(
              purchasedAt: DateTime.now(),
              totalCents: totalCents,
              financeTransactionId: Value(expenseId),
            ),
          );
      final archived =
          await (_db.update(_db.marketItems)..where(
                (item) => _activeIn(item, listId) & item.checked.equals(true),
              ))
              .write(MarketItemsCompanion(purchaseId: Value(purchaseId)));
      if (archived != selected.length)
        throw StateError('MARKET_CHECKOUT_CHANGED');
      return purchaseId;
    });
  }

  Future<T> _write<T>(Future<T> Function() operation) => _db.transaction(
    operation,
    admission: _db.localMutations.capture(expectedUid: _db.identity!.uid),
    waitForReopen: false,
  );
}

class MarketListRestricted implements Exception {
  const MarketListRestricted();
}

class MarketInsightsRestricted implements Exception {
  const MarketInsightsRestricted();
}
