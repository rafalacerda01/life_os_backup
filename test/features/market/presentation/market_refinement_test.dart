import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/market/presentation/market_screen.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

void main() {
  testWidgets(
    'market searches catalog, confirms duplicate and uses a dark drag proxy',
    (tester) async {
      final db = AppDatabase.localForTesting(
        executor: NativeDatabase.memory(),
        identity: LocalDatabaseIdentity(
          'local-v1-0d17c580-a941-4a7b-ab05-b8722bce1fd0',
        ),
        readSyntheticPlan: () => PlanLimits.free,
      );
      addTearDown(() => db.close().timeout(const Duration(seconds: 10)));
      await tester.runAsync(
        () => MarketRepository(
          db,
        ).addItem(name: 'Arroz', quantity: 1, unitPriceCents: 199),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: localAppTheme(),
            home: const MarketScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> press(String text) async {
        final finder = find.text(text).last;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder, warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      Future<void> addCoffee() async {
        await press('Adicionar item');
        final name = find.byKey(const Key('market-item-name'));
        await tester.enterText(name, 'cafe');
        await tester.pumpAndSettle();
        await press('Café');
        expect(tester.widget<TextFormField>(name).controller!.text, 'Café');
        tester.view.viewInsets = const FakeViewPadding(bottom: 265);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        await press('Salvar item');
      }

      await addCoffee();
      expect(find.text('Quantidade 1 · Sem preço'), findsOneWidget);
      await addCoffee();
      expect(find.text('Produto já na lista'), findsOneWidget);
      await press('Cancelar');
      expect(find.text('Café'), findsOneWidget);

      final handle = find.byTooltip('Arrastar para reordenar').first;
      await tester.ensureVisible(handle);
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await gesture.moveBy(const Offset(0, 70));
      await tester.pump(const Duration(milliseconds: 220));
      final proxy = find.byKey(const ValueKey('market-reorder-proxy'));
      expect(proxy, findsOneWidget);
      expect(tester.widget<Material>(proxy).color, isNot(Colors.white));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(proxy, findsNothing);

      for (final width in [320.0, 360.0, 390.0, 412.0]) {
        tester.view.physicalSize = Size(width, 780);
        for (final scale in [1.0, 1.3, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'viewport $width, scale $scale',
          );
          if (scale == 2 || width == 320) {
            expect(
              tester.widget<TabBar>(find.byType(TabBar)).isScrollable,
              isTrue,
            );
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    },
  );
}
