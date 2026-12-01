import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';

void main() {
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
