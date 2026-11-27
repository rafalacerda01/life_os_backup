import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_sync_policy.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

void main() {
  late AppDatabase database;
  late MarketRepository repository;

  setUp(() {
    database = AppDatabase.forUser(
      identity: LocalDatabaseIdentity(
        'local-v1-123e4567-e89b-42d3-a456-426614174000',
      ),
      executor: NativeDatabase.memory(
        setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
      ),
      syncPolicy: DatabaseSyncPolicy.localOnly,
    );
    repository = MarketRepository(database);
    addTearDown(database.closeDatabase);
  });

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
      await expectLater(
        repository.createList('Lista extra'),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      final premiumDb = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-68df0349-a36a-4ad7-97b1-b3dbe3f362bf',
        ),
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => PlanLimits.premium,
      );
      addTearDown(premiumDb.closeDatabase);
      final market = MarketRepository(premiumDb);
      final first = await market.createList('Feira');
      final second = await market.createList('Farmácia');
      for (var index = 0; index < 27; index++) {
        await market.createList('Lista ${index + 3}');
      }
      expect(await market.watchLists().first, hasLength(30));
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
    expect(await repository.watchHistory().first, isEmpty);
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
    final receipt = (await repository.watchHistory().first).single;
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
    final retained = (await repository.watchHistory().first).single;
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
      final history = (await repository.watchHistory().first).single;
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
      final retained = (await repository.watchHistory().first).single;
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
    expect(await repository.watchHistory().first, hasLength(1));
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
      expect(await repository.watchHistory().first, isEmpty);
      final retained = (await repository.watchList().first).single;
      expect(retained.id, coffee);
      expect(retained.checked, true);

      await repository.checkout(totalCents: 1279, recordExpense: false);
      expect(
        (await repository.watchHistory().first)
            .single
            .purchase
            .financeTransactionId,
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
      final receipts = await repository.watchHistory().first;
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
    expect(await repository.watchHistory().first, isEmpty);
    expect((await repository.watchList().first).single.checked, true);
    expect(await database.select(database.transactions).get(), isEmpty);
    expect(await database.select(database.syncQueueTable).get(), isEmpty);
  });
}
