import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';

void main() {
  testWidgets('approved price comparison is informational and usable at 2×', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MaterialApp(home: LocalPremiumScreen()));
    expect(find.text('Plano atual: Free'), findsOneWidget);
    Future<void> reach(String label) async {
      final finder = find.textContaining(label);
      for (
        var attempt = 0;
        finder.evaluate().isEmpty && attempt < 30;
        attempt++
      ) {
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets, reason: label);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      expect(finder, findsWidgets);
    }

    for (final text in [
      '19,90',
      '179,90',
      '14,99',
      '58,90',
      '24,7%',
      '238,80',
      'Contratação indisponível no momento',
      'Premium · Sem limite',
      'Listas de Mercado',
      'Itens por lista',
      'Navegação personalizada',
    ]) {
      await reach(text);
    }
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
