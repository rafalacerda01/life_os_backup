import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/premium/commercial/authority.dart';
import 'package:life_os/features/premium/commercial/checkout.dart';
import 'package:life_os/features/premium/commercial/commercial_client.dart';
import 'package:life_os/features/premium/commercial/receipt.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';

import '../../premium/commercial/commerce_contract_test.dart' as fixtures;

void main() {
  testWidgets(
    'after reboot Aurora revalidates the existing subscription without a purchase',
    (tester) async {
      const issued = 1796800000000;
      const resumed = issued + 600000;
      final issuer = fixtures.FixtureKey();
      final fingerprint = installationFingerprint(issuer.jwk);
      final storage = fixtures.MemoryReceiptStore();
      final billing = fixtures.FixtureBilling();
      var time = const CommercialTime(wall: issued, elapsed: 500, boot: 7);
      final authority = PremiumAuthority(
        verifier: ReceiptVerifier.synthetic({
          'synthetic-authority': ReceiptKey(
            x: issuer.jwk['x']!,
            y: issuer.jwk['y']!,
          ),
        }),
        installationFingerprint: fingerprint,
        store: storage,
        time: () => time,
      );
      await authority.load();
      final receipt = await fixtures.fixtureReceipt(
        issuer,
        fingerprint,
        issued,
      );
      expect(await authority.apply(ReceiptDecision(receipt)), isTrue);
      time = CommercialTime(
        wall: issued + const Duration(days: 366).inMilliseconds,
        elapsed: 20,
        boot: 8,
      );
      expect(authority.needsValidationAfterReboot, isTrue);
      time = const CommercialTime(wall: resumed, elapsed: 20, boot: 8);
      final paths = <String>[];
      final client = CommercialClient(
        installation: issuer,
        transport: (path, _) async {
          paths.add(path);
          if (path.endsWith('/installations')) {
            return (
              status: 201,
              body: {'installationId': 'fixture-installation'},
            );
          }
          if (path.endsWith('/challenges')) {
            return (
              status: 200,
              body: {'nonce': 'fixture-challenge', 'expires': resumed + 120000},
            );
          }
          return (
            status: 200,
            body: {
              'authorization': receipt,
              'status': 'unchanged',
              'entitlementId': 'fixture-entitlement',
            },
          );
        },
      );
      final checkout = CommercialCheckout(
        billing: billing,
        server: client,
        authority: authority,
        product: 'lab.lifeos.premium',
        basePlans: const {
          CommercialPlan.monthly: 'monthly',
          CommercialPlan.annual: 'annual',
        },
      );
      try {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: LocalPremiumScreen(checkout: checkout),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Validação Premium necessária'), findsOneWidget);
        expect(find.text('Plano atual: Free'), findsOneWidget);
        expect(find.textContaining('Contratar por'), findsNothing);
        await tester.tap(find.text('Validar assinatura'));
        await tester.pumpAndSettle();
        expect(find.text('Validação Premium necessária'), findsNothing);
        expect(find.text('Plano atual: Premium'), findsOneWidget);
        expect(billing.selectedPlan, isNull);
        expect(paths, contains('/commercial/entitlement/refresh'));
        expect(paths, isNot(contains('/commercial/purchases/verify')));
      } finally {
        await tester.pumpWidget(const SizedBox());
        checkout.dispose();
        await authority.close();
        await billing.updates.close();
      }
    },
  );

  testWidgets(
    'Aurora presents the annual offer first and compares actual access at 2×',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const LocalPremiumScreen(),
        ),
      );
      expect(find.text('Plano atual: Free'), findsOneWidget);
      expect(find.text('Itens por lista'), findsNothing);
      Future<Finder> reach(String label) async {
        final finder = find.textContaining(label);
        for (
          var attempt = 0;
          finder.evaluate().isEmpty && attempt < 30;
          attempt++
        ) {
          await tester.drag(find.byType(ListView), const Offset(0, -205));
          await tester.pumpAndSettle();
        }
        expect(finder, findsWidgets, reason: label);
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
        return finder.first;
      }

      for (final text in [
        'Premium anual',
        '179,90',
        '14,99',
        '58,90',
        '24,7%',
        '238,80',
      ]) {
        await reach(text);
      }
      final monthly = await reach('Premium mensal');
      await tester.tap(monthly);
      await tester.pumpAndSettle();
      final monthlyControl = find.ancestor(
        of: monthly,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.selected == true,
        ),
      );
      expect(monthlyControl, findsOneWidget);
      expect(
        find.descendant(
          of: monthlyControl,
          matching: find.textContaining('19,90'),
        ),
        findsOneWidget,
      );
      await reach('Contratação indisponível');
      final compare = await reach('Comparar Free e Premium');
      await tester.tap(compare);
      await tester.pumpAndSettle();
      for (final label in [
        'Premium · Sem limite',
        'Listas de Mercado',
        'Itens por lista',
        'Free · 30',
        'Navegação personalizada',
      ]) {
        await reach(label);
      }
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Aurora repaints the reflections and suspends them out of foreground',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        const MaterialApp(home: LocalPremiumScreen(plan: PlanLimits.premium)),
      );
      expect(find.text('Plano atual: Premium'), findsOneWidget);
      final reflection = tester
          .widget<CustomPaint>(
            find
                .byWidgetPredicate(
                  (w) =>
                      w is CustomPaint &&
                      w.foregroundPainter?.runtimeType.toString() ==
                          '_CardReflection',
                )
                .first,
          )
          .foregroundPainter!;
      var updates = 0;
      void count() => updates++;
      reflection.addListener(count);
      await tester.pump(const Duration(milliseconds: 450));
      expect(updates, greaterThan(0));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      final stopped = updates;
      await tester.pump(const Duration(milliseconds: 700));
      expect(updates, stopped);
      reflection.removeListener(count);
      await tester.pumpWidget(const SizedBox());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(tester.takeException(), isNull);
    },
  );
}
