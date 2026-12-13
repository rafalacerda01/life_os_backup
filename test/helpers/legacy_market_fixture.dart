import 'package:drift/drift.dart' show Value;
import 'package:life_os/core/database/app_database.dart';

/// Represents a v24 installation that already has its original list.
Future<void> seedLegacyMarketList(AppDatabase db) async {
  await db
      .into(db.marketLists)
      .insert(
        MarketListsCompanion.insert(
          id: const Value(0),
          name: 'Minha lista',
          usableOnFree: const Value(true),
        ),
      );
}
