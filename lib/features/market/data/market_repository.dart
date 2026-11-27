import 'package:drift/drift.dart';

import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/security/input_sanitizer.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

typedef MarketReceipt = ({MarketPurchase purchase, List<MarketItem> items});

extension MarketItemPrice on MarketItem {
  int? get totalCents {
    final unitPrice = unitPriceCents;
    return unitPrice == null ? null : unitPrice * quantity;
  }
}

class MarketRepository {
  MarketRepository(this._db) : _finance = FinanceRepository.local(_db);

  final AppDatabase _db;
  final FinanceRepository _finance;
  static const maxTotalCents = 100000000000;
  static const defaultList = MarketList(id: 0, name: 'Minha lista');

  Stream<List<MarketList>> watchLists() =>
      (_db.select(_db.marketLists)
            ..orderBy([(list) => OrderingTerm.asc(list.id)]))
          .watch()
          .map((lists) => [defaultList, ...lists]);

  Future<int> createList(String name) => _write(() async {
    final cleanName = _cleanName(name);
    final limit = _db.localPlan.marketLists;
    final count = _db.marketLists.id.count();
    final namedLists = await (_db.selectOnly(
      _db.marketLists,
    )..addColumns([count])).map((row) => row.read(count)!).getSingle();
    if (!const QuotaService().canCreate(
      limit: limit,
      currentCount: namedLists + 1,
    )) {
      throw PlanQuotaExceeded(QuotaResource.marketLists, limit.maximum);
    }
    return _db
        .into(_db.marketLists)
        .insert(MarketListsCompanion.insert(name: cleanName));
  });

  Expression<bool> _activeIn($MarketItemsTable items, int listId) =>
      items.purchaseId.isNull() &
      (listId == defaultList.id
          ? items.listId.isNull()
          : items.listId.equals(listId));

  SimpleSelectStatement<$MarketItemsTable, MarketItem> _listQuery(int listId) =>
      _db.select(_db.marketItems)
        ..where((item) => _activeIn(item, listId))
        ..orderBy([
          (item) => OrderingTerm.asc(item.position),
          (item) => OrderingTerm.asc(item.id),
        ]);

  Stream<List<MarketItem>> watchList({int listId = 0}) =>
      _listQuery(listId).watch();

  Stream<List<MarketReceipt>> watchHistory() {
    final purchases = _db.marketPurchases;
    final items = _db.marketItems;
    final query = _db.select(purchases).join([
      leftOuterJoin(items, items.purchaseId.equalsExp(purchases.id)),
    ])..orderBy([OrderingTerm.desc(purchases.id), OrderingTerm.asc(items.id)]);
    return query.watch().map((rows) {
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

  Future<void> addItem({
    required String name,
    required int quantity,
    int? unitPriceCents,
    int listId = 0,
  }) async {
    final input = _itemData(name, quantity, unitPriceCents);
    await _write(() async {
      if (listId != defaultList.id) {
        final list = await (_db.select(
          _db.marketLists,
        )..where((row) => row.id.equals(listId))).getSingleOrNull();
        if (list == null) throw StateError('MARKET_LIST_UNAVAILABLE');
      }
      final maxPosition = _db.marketItems.position.max();
      final query = _db.selectOnly(_db.marketItems)
        ..addColumns([maxPosition])
        ..where(_activeIn(_db.marketItems, listId));
      final last = (await query.getSingle()).read(maxPosition) ?? 0;
      await _db
          .into(_db.marketItems)
          .insert(
            input.copyWith(
              listId: Value(listId == defaultList.id ? null : listId),
              position: Value(last + 1),
            ),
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

  Future<void> _updateActiveItem(int id, MarketItemsCompanion values) =>
      _write(() async {
        final changed =
            await (_db.update(_db.marketItems)..where(
                  (item) => item.id.equals(id) & item.purchaseId.isNull(),
                ))
                .write(values);
        if (changed != 1) throw StateError('MARKET_ITEM_UNAVAILABLE');
      });

  Future<void> reorder(int listId, List<int> orderedIds) {
    final ids = List<int>.of(orderedIds);
    return _write(() async {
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
