import '../../../helpers/legacy_market_fixture.dart';

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';

void main() {
  for (final initialCount in [42, 50]) {
    test(
      'a reopened Free list preserves $initialCount previously stored items',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'lifeos-s38-quota-',
        );
        addTearDown(() => directory.delete(recursive: true));
        final file = File('${directory.path}/synthetic.sqlite');
        final identity = LocalDatabaseIdentity(
          'local-v1-68df0349-a36a-4ad7-97b1-b3dbe3f362bf',
        );
        var plan = PlanLimits.premium;
        AppDatabase open() => AppDatabase.localForTesting(
          executor: NativeDatabase(file),
          identity: identity,
          readSyntheticPlan: () => plan,
        );

        var db = open();
        addTearDown(() => db.close());
        await seedLegacyMarketList(db);
        var market = MarketRepository(db);
        await market.addItem(
          name: 'Compra sintética',
          quantity: 2,
          unitPriceCents: 222,
        );
        final purchased = (await market.watchList().first).single;
        await market.setChecked(purchased.id, true);
        await market.checkout(totalCents: 444, recordExpense: true);
        final receipt = (await market.watchHistory().first).single.purchase;
        expect(receipt.financeTransactionId, isNotNull);
        for (var index = 0; index < initialCount; index++) {
          await market.addItem(
            name: 'Item sintético $index',
            quantity: 3,
            unitPriceCents: 123,
          );
        }
        final original = await market.watchList().first;
        if (initialCount == 50) {
          await expectLater(
            market.addItem(name: 'Acima do Premium', quantity: 1),
            throwsA(isA<PlanQuotaExceeded>()),
          );
        }
        await db.close();

        plan = PlanLimits.free;
        db = open();
        market = MarketRepository(db);
        final reopened = await market.watchList().first;
        expect(reopened, original);
        expect(
          reopened.fold<int>(0, (total, item) => total + item.totalCents!),
          initialCount * 369,
        );
        await expectLater(
          market.addItem(
            name: reopened.first.name,
            quantity: 2,
            allowDuplicate: true,
          ),
          throwsA(
            isA<PlanQuotaExceeded>().having(
              (e) => e.resource,
              'resource',
              QuotaResource.marketListItems,
            ),
          ),
        );
        await market.editItem(
          reopened.first.id,
          name: 'Editado',
          quantity: 7,
          unitPriceCents: 117,
        );
        await market.setChecked(reopened.first.id, true);
        await market.reorder(
          MarketRepository.defaultListId,
          reopened.reversed.map((i) => i.id).toList(),
        );
        final edited = await market.watchList().first;
        expect(edited.last.totalCents, 819);
        expect(edited.last.checked, isTrue);
        for (final removed in edited.take(edited.length - 29)) {
          await market.removeItem(removed.id);
        }
        await market.addItem(name: 'Reposição dentro da cota', quantity: 1);
        expect(await market.watchList().first, hasLength(30));
        final storedReceipt =
            (await db.select(db.marketPurchases).get()).single;
        expect(storedReceipt.id, receipt.id);
        expect(
          storedReceipt.financeTransactionId,
          receipt.financeTransactionId,
        );
        expect(storedReceipt.totalCents, 444);
      },
    );
  }
}
