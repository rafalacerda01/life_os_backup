import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/presentation/cycle/cycle_setup_screen.dart';

void main() {
  testWidgets('five guided steps allow unknown dates and durations', (
    tester,
  ) async {
    CycleActivationOptions? received;
    bool? protection;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CycleSetupScreen(
            today: DateTime.utc(2026, 11, 30),
            saving: false,
            onFinish: (options, protect) {
              received = options;
              protection = protect;
            },
          ),
        ),
      ),
    );
    Future<void> proceed(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await proceed('Continuar');
    await tester.enterText(find.byType(TextFormField), '31/11/2026');
    await proceed('Continuar');
    expect(find.textContaining('Informe uma data válida'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '');
    await proceed('Continuar');
    expect(find.text('Durações habituais'), findsOneWidget);
    await proceed('Continuar');
    await tester.tap(find.text('Controle de anticoncepcional'));
    await tester.tap(find.text('Exigir credencial do Android'));
    await tester.pumpAndSettle();
    await proceed('Continuar');
    await proceed('Concluir configuração');
    expect(received, (
      lastStart: null,
      usualCycleDays: null,
      usualPeriodDays: null,
      contraceptiveTracking: true,
    ));
    expect(protection, isTrue);
  });
}
