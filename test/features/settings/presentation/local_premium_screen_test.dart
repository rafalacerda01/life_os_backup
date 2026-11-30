import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/premium/presentation/local_premium_screen.dart';

void main() {
  testWidgets('local Premium comparison has no transactional controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LocalPremiumScreen()));
    expect(find.text('Plano atual: Free'), findsOneWidget);
    expect(
      find.textContaining(
        'contratação e a restauração de compras estão indisponíveis',
      ),
      findsOneWidget,
    );
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -450));
    await tester.pumpAndSettle();
    Finder quota(String label, String amount) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
      matching: find.text(amount),
    );
    expect(quota('Listas de Mercado', '50'), findsOneWidget);
    expect(quota('Itens por lista', '50'), findsWidgets);
    expect(quota('Tarefas ativas', 'Sem limite'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Assinar'), findsNothing);
    expect(find.textContaining('R\$'), findsNothing);
  });
}
