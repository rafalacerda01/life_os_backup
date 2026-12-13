import '../../../helpers/legacy_market_fixture.dart';

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:life_os/features/finance/presentation/providers/finance_provider.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/market/presentation/market_screen.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

final _profile = LocalDatabaseIdentity(
  'local-v1-0d17c580-a941-4a7b-ab05-b8722bce1fd0',
);

void main() {
  test(
    'ledger reativo muda apenas com lançamento financeiro confirmado',
    () async {
      final db = AppDatabase.localForTesting(
        executor: NativeDatabase.memory(),
        identity: _profile,
        readSyntheticPlan: () => PlanLimits.free,
      );
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      final subscription = container.listen(
        localFinanceLedgerProvider,
        (_, _) {},
      );
      addTearDown(() async {
        subscription.close();
        container.dispose();
        await db.close();
      });
      await seedLegacyMarketList(db);
      final market = MarketRepository(db);

      Future<FinanceLedger> balance(double expected, int count) async {
        for (var i = 0; i < 180; i++) {
          final ledger = container.read(localFinanceLedgerProvider);
          if (ledger.hasError) throw ledger.error!;
          final visible = ledger.value;
          if (visible != null &&
              visible.transactions.length == count &&
              calculateFinanceSummary(visible.transactions).balance ==
                  expected) {
            expect(visible.owner, _profile);
            return visible;
          }
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        fail('Saldo esperado $expected, com $count transações.');
      }

      await balance(0, 0);
      Future<int> addIncome(double amount) => db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Entrada sintética',
              amount: amount,
              type: 'income',
              category: 'Trabalho',
              date: DateTime(2026, 11, 28),
            ),
          );
      await addIncome(.10);
      final edited = await addIncome(.20);
      await balance(.30, 2);

      Future<void> checkout(bool linked) async {
        await market.addItem(
          name: 'Produto sintético',
          quantity: 1,
          unitPriceCents: 51,
        );
        final item = (await market.watchList(listId: 0).first).single;
        await market.setChecked(item.id, true);
        await balance(.30, 2);
        final marked = await market.watchList(listId: 0).first;
        await market.checkout(
          totalCents: 51,
          recordExpense: linked,
          expectedItems: marked,
        );
      }

      await checkout(false);
      await balance(.30, 2);
      await checkout(true);
      final after = await balance(-.21, 3);
      expect(
        DashboardRepository()
            .generateDashboard(
              transactions: after.transactions,
              studyData: null,
              healthData: null,
              taskList: const [],
              medicationsList: const [],
            )
            .financeBalance,
        -.21,
      );

      await (db.update(db.transactions)..where((row) => row.id.equals(edited)))
          .write(const TransactionsCompanion(amount: Value(.80)));
      await balance(.39, 3);
      await (db.update(db.transactions)..where((row) => row.id.equals(edited)))
          .write(const TransactionsCompanion(isDeleted: Value(true)));
      await balance(-.41, 2);
    },
  );

  testWidgets('card distingue vazio, saldo negativo e falha do ledger', (
    tester,
  ) async {
    final values = StreamController<FinanceLedger>.broadcast(sync: true);
    addTearDown(values.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localFinanceLedgerProvider.overrideWith((ref) => values.stream),
        ],
        child: const MaterialApp(home: Scaffold(body: MarketBalanceCard())),
      ),
    );
    final amount = find.byKey(const ValueKey('market-finance-balance'));
    expect(find.text('Carregando saldo…'), findsOneWidget);
    values.add((owner: _profile, transactions: const []));
    await tester.pump();
    expect(tester.widget<Text>(amount).data, contains('0,00'));
    expect(find.text('Nenhuma transação registrada'), findsOneWidget);
    values.add((
      owner: _profile,
      transactions: [
        Transaction(
          id: 1,
          title: 'Compra sintética',
          amount: .21,
          type: 'expense',
          category: 'Compras',
          date: DateTime(2026, 11, 28),
          isDeleted: false,
        ),
      ],
    ));
    await tester.pump();
    expect(tester.widget<Text>(amount).data, contains('0,21'));
    expect(tester.widget<Text>(amount).data, contains('-'));
    values.addError(StateError('fixture de leitura'));
    await tester.pump();
    expect(find.text('Saldo indisponível'), findsOneWidget);
    expect(amount, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
