import '../../../helpers/legacy_market_fixture.dart';

import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/market/data/market_product_catalog.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

void main() {
  test('approved catalog has 25 distinct accent-insensitive product names', () {
    expect(marketQuickProducts, hasLength(25));
    expect(marketQuickProducts.map(marketNameKey).toSet(), hasLength(25));
    expect(marketNameKey('  PAPEL   HIGIÊNICO '), 'papel higienico');
    expect(marketNameKey('Cafe\u0301'), 'cafe');
  });

  late AppDatabase database;
  late MarketRepository repository;

  setUp(() async {
    database = AppDatabase.forUser(
      identity: LocalDatabaseIdentity(
        'local-v1-123e4567-e89b-42d3-a456-426614174000',
      ),
      executor: NativeDatabase.memory(
        setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
      ),
      syncPolicy: DatabaseSyncPolicy.localOnly,
    );
    await seedLegacyMarketList(database);
    repository = MarketRepository(database);
    addTearDown(database.closeDatabase);
  });

  test(
    'duplicates require explicit confirmation without replacing price or quantity',
    () async {
      await repository.addItem(
        name: 'Café',
        quantity: 2,
        unitPriceCents: 103,
        allowDuplicate: false,
      );
      await expectLater(
        repository.addItem(name: ' CAFe ', quantity: 9, allowDuplicate: false),
        throwsA(isA<MarketDuplicateItem>()),
      );
      final original = (await repository.watchList().first).single;
      expect(original.quantity, 2);
      expect(original.unitPriceCents, 103);
      await repository.addItem(name: 'Cafe', quantity: 9, allowDuplicate: true);
      final separate = await repository.watchList().first;
      expect(separate, hasLength(2));
      expect(separate.first.id, original.id);
      expect(separate.last.unitPriceCents, isNull);
    },
  );

  Future<List<MarketReceipt>> storedHistory() async {
    final purchases = await (database.select(
      database.marketPurchases,
    )..orderBy([(purchase) => OrderingTerm.desc(purchase.id)])).get();
    return [
      for (final purchase in purchases)
        (
          purchase: purchase,
          items: await (database.select(
            database.marketItems,
          )..where((item) => item.purchaseId.equals(purchase.id))).get(),
        ),
    ];
  }

  Future<int> checkItem(String name) async {
    await repository.addItem(name: name, quantity: 1);
    final item = (await repository.watchList().first).singleWhere(
      (item) => item.name == name,
    );
    await repository.setChecked(item.id, true);
    return item.id;
  }

  test(
    'additional lists enforce the injected Premium quota independently of Free data',
    () async {
      final premiumDb = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-68df0349-a36a-4ad7-97b1-b3dbe3f362bf',
        ),
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => PlanLimits.premium,
      );
      addTearDown(premiumDb.closeDatabase);
      await seedLegacyMarketList(premiumDb);
      final market = MarketRepository(premiumDb);
      final first = await market.createList('Feira');
      final second = await market.createList('Farmácia');
      for (var index = 0; index < 47; index++) {
        await market.createList('Lista ${index + 3}');
      }
      expect(await market.watchLists().first, hasLength(50));
      await expectLater(
        market.createList('Acima da cota'),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      await market.addItem(
        listId: first,
        name: 'Pera',
        quantity: 2,
        unitPriceCents: 150,
      );
      await market.addItem(
        listId: first,
        name: 'Mamão',
        quantity: 1,
        unitPriceCents: 220,
      );
      await market.addItem(listId: second, name: 'Gaze', quantity: 1);
      final items = await market.watchList(listId: first).first;
      final other = (await market.watchList(listId: second).first).single;
      expect(items.map((item) => item.totalCents), [300, 220]);
      await expectLater(
        market.reorder(first, [other.id, items.first.id]),
        throwsStateError,
      );
      await market.reorder(first, [items.last.id, items.first.id]);
      expect(
        (await market.watchList(listId: first).first).map((item) => item.name),
        ['Mamão', 'Pera'],
      );
      expect(await market.watchList().first, isEmpty);
      await market.setChecked(items.first.id, true);
      await market.setChecked(other.id, true);
      final selection = (await market.watchList(listId: first).first)
          .where((item) => item.checked)
          .toList();
      await market.editItem(
        items.first.id,
        name: 'Pera',
        quantity: 3,
        unitPriceCents: 150,
      );
      await expectLater(
        market.checkout(
          listId: first,
          totalCents: 300,
          recordExpense: true,
          expectedItems: selection,
        ),
        throwsStateError,
      );
      final checked = (await market.watchList(listId: first).first)
          .where((item) => item.checked)
          .toList();
      final results = await Future.wait([
        for (var index = 0; index < 2; index++)
          market
              .checkout(
                listId: first,
                totalCents: 450,
                recordExpense: true,
                expectedItems: checked,
              )
              .then<bool>((_) => true, onError: (Object _) => false),
      ]);
      expect(results.where((result) => result), hasLength(1));
      final receipt = (await market.watchHistory().first).single;
      expect(receipt.items.single.totalCents, 450);
      expect(receipt.purchase.totalCents, 450);
      expect(
        (await premiumDb.select(premiumDb.transactions).get()).single.id,
        receipt.purchase.financeTransactionId,
      );
      expect(
        (await market.watchList(listId: second).first).single.checked,
        isTrue,
      );
    },
  );

  test(
    'Free list quota is atomic, and deletion and editing free a slot without touching receipts',
    () async {
      for (var index = 0; index < 8; index++) {
        await repository.createList('Free $index');
      }
      final attempts = await Future.wait([
        for (var index = 0; index < 3; index++)
          repository
              .createList('Última $index')
              .then<int?>(
                (id) => id,
                onError: (Object error) {
                  expect(error, isA<PlanQuotaExceeded>());
                  return null;
                },
              ),
      ]);
      final last = attempts.whereType<int>().single;
      expect(await repository.watchLists().first, hasLength(10));
      final item = await checkItem('Recibo da lista de origem');
      await repository.checkout(totalCents: 475, recordExpense: true);
      await repository.renameList(last, 'Renomeada');
      await repository.deleteList(MarketRepository.defaultListId);
      final replacement = await repository.createList('Vaga liberada');
      expect(replacement, isNot(last));
      final receipt = (await storedHistory()).single;
      expect(receipt.items.single.id, item);
      expect(receipt.items.single.listId, isNull);
      expect(
        (await database.select(database.transactions).get()).single.id,
        receipt.purchase.financeTransactionId,
      );
      expect(
        () => repository.watchHistory(),
        throwsA(isA<MarketInsightsRestricted>()),
      );
      expect(
        () => repository.watchMonthlyReport(DateTime(2026, 11), 6),
        throwsA(isA<MarketInsightsRestricted>()),
      );
    },
  );

  test(
    '29 Free rows leave only one item slot and full lists remain editable and reorderable',
    () async {
      for (var index = 0; index < 29; index++) {
        await repository.addItem(name: 'Free item $index', quantity: 999);
      }
      final results = await Future.wait([
        for (var index = 0; index < 3; index++)
          repository
              .addItem(name: 'Concorrente $index', quantity: 2)
              .then(
                (_) => true,
                onError: (Object error) {
                  expect(
                    error,
                    isA<PlanQuotaExceeded>().having(
                      (value) => value.resource,
                      'resource',
                      QuotaResource.marketListItems,
                    ),
                  );
                  return false;
                },
              ),
      ]);
      expect(results.where((result) => result), hasLength(1));
      final full = await repository.watchList().first;
      expect(full, hasLength(30));
      await repository.editItem(
        full.first.id,
        name: 'Editado',
        quantity: 999,
        unitPriceCents: 3,
      );
      await repository.setChecked(full.first.id, true);
      await repository.setChecked(full.first.id, false);
      await repository.reorder(
        MarketRepository.defaultListId,
        full.reversed.map((item) => item.id).toList(),
      );
      expect((await repository.watchList().first).first.id, full.last.id);
      await repository.removeItem(full.first.id);
      await repository.addItem(name: 'Reposição', quantity: 2);
      expect(await repository.watchList().first, hasLength(30));
    },
  );

  test(
    'downgrade preserves checkout links and limits active choices without destroying stored lists',
    () async {
      var plan = PlanLimits.premium;
      final paidDb = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-7818ef82-40f9-4322-91eb-d2726dd6fdcd',
        ),
        executor: NativeDatabase.memory(
          setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
        ),
        readSyntheticPlan: () => plan,
      );
      addTearDown(paidDb.closeDatabase);
      await seedLegacyMarketList(paidDb);
      final market = MarketRepository(paidDb);
      for (var index = 0; index < 11; index++) {
        await market.createList('Premium $index');
      }
      final all = await market.watchLists().first;
      final restricted = all.last.id;
      await market.addItem(listId: restricted, name: 'Vinculado', quantity: 2);
      final checked = (await market.watchList(listId: restricted).first).single;
      await market.setChecked(checked.id, true);
      await market.checkout(
        listId: restricted,
        totalCents: 750,
        recordExpense: true,
      );
      await market.addItem(listId: restricted, name: 'Pendente', quantity: 3);
      final pending = (await market.watchList(listId: restricted).first).single;
      final paid = (await market.watchHistory().first).single;

      plan = PlanLimits.free;
      final freeCatalog = await market.watchCatalog().first;
      expect(freeCatalog.lists, hasLength(12));
      expect(freeCatalog.usableIds, hasLength(10));
      expect(freeCatalog.usableIds, isNot(contains(restricted)));
      expect(
        () => market.watchHistory(),
        throwsA(isA<MarketInsightsRestricted>()),
      );
      await expectLater(
        market.createList('Outra'),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      await expectLater(
        market.setChecked(pending.id, true),
        throwsA(isA<MarketListRestricted>()),
      );
      await expectLater(
        market.prepareShare(restricted),
        throwsA(isA<MarketListRestricted>()),
      );
      await expectLater(
        market.chooseUsableLists(all.take(11).map((item) => item.id).toSet()),
        throwsArgumentError,
      );
      final chosen = {for (final list in all.skip(2)) list.id};
      await market.chooseUsableLists(chosen);
      expect((await market.watchCatalog().first).usableIds, chosen);
      expect(
        (await market.prepareShare(restricted)).items.single.id,
        pending.id,
      );
      await market.renameList(restricted, 'Escolhida');
      await market.deleteList(all.first.id);
      expect(await market.watchLists().first, hasLength(11));

      plan = PlanLimits.premium;
      expect((await market.watchCatalog().first).usableIds, hasLength(11));
      expect(
        (await market.watchHistory().first).single.purchase,
        paid.purchase,
      );
      expect(
        (await market.watchList(listId: restricted).first).single,
        pending,
      );
    },
  );

  test(
    'monthly totals use only confirmed integer cents and handle a zero comparison month',
    () async {
      final paidDb = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-9f8bbc4e-6c4d-4d3c-931a-d086a9761042',
        ),
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => PlanLimits.premium,
      );
      addTearDown(paidDb.closeDatabase);
      await seedLegacyMarketList(paidDb);
      final market = MarketRepository(paidDb);
      final empty = await market
          .watchMonthlyReport(DateTime(2026, 11), 3)
          .first;
      expect(empty.purchases, 0);
      expect(empty.changePercent, isNull);
      await paidDb
          .into(paidDb.marketPurchases)
          .insert(
            MarketPurchasesCompanion.insert(
              purchasedAt: DateTime(2026, 11, 1),
              totalCents: 1200,
            ),
          );
      final withoutPrior = await market
          .watchMonthlyReport(DateTime(2026, 11), 3)
          .first;
      expect(withoutPrior.changePercent, isNull);
      await FinanceRepository.local(paidDb).addLocalExpense(
        title: 'Despesa de compra',
        amount: 8,
        category: 'Alimentação',
      );
      final expense = await paidDb.select(paidDb.transactions).getSingle();
      await paidDb
          .into(paidDb.marketPurchases)
          .insert(
            MarketPurchasesCompanion.insert(
              purchasedAt: DateTime(2026, 10, 31, 23, 59),
              totalCents: 800,
              financeTransactionId: Value(expense.id),
            ),
          );
      await paidDb
          .into(paidDb.marketPurchases)
          .insert(
            MarketPurchasesCompanion.insert(
              purchasedAt: DateTime(2026, 12, 1),
              totalCents: 4000,
            ),
          );
      final report = await market
          .watchMonthlyReport(DateTime(2026, 11), 3)
          .first;
      expect(report.months.map((month) => month.cents), [0, 800, 1200]);
      expect(report.purchases, 2);
      expect(report.averageCents, 667);
      expect(report.highestCents, 1200);
      expect(report.changePercent, 50);
    },
  );

  test(
    'full 50 × 50 capacity reads only the selected list and retains quota on moves',
    () async {
      final paidDb = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-f8af6ef5-637b-4482-9793-78c41ca2beb8',
        ),
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => PlanLimits.premium,
      );
      addTearDown(paidDb.closeDatabase);
      await seedLegacyMarketList(paidDb);
      final market = MarketRepository(paidDb);
      final fixture = Stopwatch()..start();
      final rssStart = ProcessInfo.currentRss;
      for (var index = 1; index < 50; index++) {
        await market.createList('Lista $index');
      }
      final lists = await market.watchLists().first;
      for (final list in lists) {
        for (var index = 0; index < 50; index++) {
          await market.addItem(
            listId: list.id,
            name: 'Item ${list.id} $index',
            quantity: 12,
            unitPriceCents: 25,
          );
        }
      }
      fixture.stop();
      final list = lists.last.id;
      final opening = Stopwatch()..start();
      final items = await market.watchList(listId: list).first;
      opening.stop();
      expect(items, hasLength(50));
      expect(
        await paidDb
            .customSelect('SELECT COUNT(*) AS count FROM market_items')
            .map((row) => row.read<int>('count'))
            .getSingle(),
        2500,
      );
      await expectLater(
        market.addItem(listId: list, name: 'Acima da cota', quantity: 1),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      final reorder = Stopwatch()..start();
      await market.reorder(
        list,
        items.reversed.map((item) => item.id).toList(),
      );
      reorder.stop();
      expect(
        (await market.watchList(listId: list).first).first.id,
        items.last.id,
      );
      final aggregation = Stopwatch()..start();
      expect(
        (await market.watchMonthlyReport(DateTime(2026, 11), 12).first)
            .purchases,
        0,
      );
      aggregation.stop();
      debugPrint(
        'MARKET_CAPACITY_METRICS fixturesMs=${fixture.elapsedMilliseconds} openUs=${opening.elapsedMicroseconds} reorderUs=${reorder.elapsedMicroseconds} aggregateUs=${aggregation.elapsedMicroseconds} rssDeltaBytes=${ProcessInfo.currentRss - rssStart}',
      );
    },
  );

  test('validates item quantities, amount and empty selection', () async {
    await expectLater(
      repository.addItem(name: ' ', quantity: 1),
      throwsArgumentError,
    );
    await expectLater(
      repository.addItem(name: 'Arroz', quantity: 0),
      throwsArgumentError,
    );
    expect(
      () => repository.checkout(totalCents: 0, recordExpense: false),
      throwsArgumentError,
    );
    await expectLater(
      repository.checkout(totalCents: 500, recordExpense: false),
      throwsStateError,
    );
    expect(await repository.watchList().first, isEmpty);
    expect(await storedHistory(), isEmpty);
  });

  test('edits active items and keeps archived items tied to expense', () async {
    final rice = await checkItem('Arroz');
    await repository.editItem(rice, name: 'Arroz integral', quantity: 2);
    await repository.addItem(name: 'Café', quantity: 3);
    await repository.addItem(name: 'Suco', quantity: 1);
    final juice = (await repository.watchList().first).singleWhere(
      (item) => item.name == 'Suco',
    );
    await repository.removeItem(juice.id);

    final purchase = await repository.checkout(
      totalCents: 4875,
      recordExpense: true,
    );
    final list = await repository.watchList().first;
    expect(list.single.name, 'Café');
    final receipt = (await storedHistory()).single;
    expect(receipt.purchase.id, purchase);
    expect(receipt.purchase.totalCents, 4875);
    expect(receipt.items.single.name, 'Arroz integral');
    expect(receipt.items.single.quantity, 2);
    final expense = (await database.select(database.transactions).get()).single;
    expect(receipt.purchase.financeTransactionId, expense.id);
    expect(expense.amount, 48.75);
    expect(expense.type, 'expense');
    expect(await database.select(database.syncQueueTable).get(), isEmpty);
    await expectLater(repository.setChecked(rice, false), throwsStateError);
    await expectLater(repository.removeItem(rice), throwsStateError);
    await FinanceRepository.local(database).deleteTransaction(expense.id);
    final retained = (await storedHistory()).single;
    expect(retained.purchase.financeTransactionId, isNull);
    expect(retained.items, receipt.items);
    expect(retained.purchase.totalCents, 4875);
  });

  test(
    'a linked expense permits descriptive corrections and preserves its receipt',
    () async {
      await checkItem('Café sintético');
      await repository.checkout(totalCents: 4875, recordExpense: true);
      final finance = FinanceRepository.local(database);
      final original = await database.select(database.transactions).getSingle();
      final history = (await storedHistory()).single;
      final draft = await finance.prepareLocalEdit(
        owner: database.identity!,
        original: original,
      );
      expect(draft.marketLinked, true);
      Future<void> save(double amount, String type) =>
          finance.updateLocalTransaction(
            draft,
            title: 'Compra corrigida',
            amount: amount,
            type: type,
            category: 'Compras',
          );
      await expectLater(
        save(48.76, 'expense'),
        throwsA(isA<FinanceMarketExpenseEditRestricted>()),
      );
      await expectLater(
        save(48.75, 'income'),
        throwsA(isA<FinanceMarketExpenseEditRestricted>()),
      );
      expect(
        await database.select(database.transactions).getSingle(),
        original,
      );
      await save(48.75, 'expense');
      final revised = await database.select(database.transactions).getSingle();
      expect(revised.id, original.id);
      expect(revised.firestoreId, original.firestoreId);
      expect(revised.amount, original.amount);
      expect(revised.type, original.type);
      expect(revised.category, 'Compras');
      expect(revised.title, 'Compra corrigida');
      final retained = (await storedHistory()).single;
      expect(retained.purchase, history.purchase);
      expect(retained.items, history.items);
      expect(await database.select(database.syncQueueTable).get(), isEmpty);
    },
  );

  test('two checkouts admit a single purchase for a selection', () async {
    await checkItem('Café');
    final first = repository.checkout(totalCents: 597, recordExpense: true);
    final second = repository.checkout(totalCents: 597, recordExpense: true);
    await expectLater(second, throwsStateError);
    await first;
    expect(await storedHistory(), hasLength(1));
    expect(await database.select(database.transactions).get(), hasLength(1));
  });

  test(
    'quota failure preserves the selection and allows purchase without expense',
    () async {
      final finance = FinanceRepository.local(database);
      for (var i = 0; i < 10; i++) {
        await finance.addLocalExpense(
          title: 'Sintético $i',
          amount: 1,
          category: 'Outros',
        );
      }
      final coffee = await checkItem('Café');
      final before = await database.select(database.transactions).get();
      await expectLater(
        repository.checkout(totalCents: 1279, recordExpense: true),
        throwsA(
          isA<PlanQuotaExceeded>().having(
            (error) => error.maximum,
            'maximum',
            10,
          ),
        ),
      );
      expect(await database.select(database.transactions).get(), before);
      expect(await storedHistory(), isEmpty);
      final retained = (await repository.watchList().first).single;
      expect(retained.id, coffee);
      expect(retained.checked, true);

      await repository.checkout(totalCents: 1279, recordExpense: false);
      expect(
        (await storedHistory()).single.purchase.financeTransactionId,
        isNull,
      );
      expect(await database.select(database.transactions).get(), before);
      expect(await database.select(database.syncQueueTable).get(), isEmpty);
    },
  );

  test(
    'a manual transaction and a market checkout compete for the last slot',
    () async {
      final finance = FinanceRepository.local(database);
      Future<int> expense(String title) =>
          finance.addLocalExpense(title: title, amount: 1, category: 'Outros');
      for (var number = 1; number < 10; number++) {
        await expense('free-$number');
      }
      final item = await checkItem('Último item');

      Future<bool> admitted(Future<int> attempt) async {
        try {
          await attempt;
          return true;
        } on PlanQuotaExceeded catch (error) {
          expect(error.maximum, 10);
          return false;
        }
      }

      final result = await Future.wait([
        admitted(repository.checkout(totalCents: 250, recordExpense: true)),
        admitted(expense('manual-final-slot')),
      ]);
      expect(result.where((accepted) => accepted), hasLength(1));
      final transactions = await database.select(database.transactions).get();
      expect(transactions, hasLength(10));
      final receipts = await storedHistory();
      if (result.first) {
        expect(receipts.single.items.single.id, item);
        expect(
          transactions
              .singleWhere(
                (row) =>
                    row.id == receipts.single.purchase.financeTransactionId,
              )
              .amount,
          2.50,
        );
        expect(await repository.watchList().first, isEmpty);
      } else {
        expect(receipts, isEmpty);
        expect((await repository.watchList().first).single.id, item);
        expect(
          transactions.where((row) => row.title == 'manual-final-slot'),
          hasLength(1),
        );
      }
      expect(await database.select(database.syncQueueTable).get(), isEmpty);
    },
  );

  test('late SQL error rolls back expense and receipt together', () async {
    await checkItem('Arroz');
    await database.customStatement('''
      CREATE TEMP TRIGGER fail_market_checkout
      BEFORE UPDATE OF purchase_id ON market_items
      BEGIN SELECT RAISE(ABORT, 'SYNTHETIC_MARKET_FAILURE'); END
    ''');
    await expectLater(
      repository.checkout(totalCents: 481, recordExpense: true),
      throwsA(
        predicate(
          (Object? error) =>
              error.toString().contains('SYNTHETIC_MARKET_FAILURE'),
        ),
      ),
    );
    expect(await storedHistory(), isEmpty);
    expect((await repository.watchList().first).single.checked, true);
    expect(await database.select(database.transactions).get(), isEmpty);
    expect(await database.select(database.syncQueueTable).get(), isEmpty);
  });
}
