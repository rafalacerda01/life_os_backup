import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/health/data/repositories/cycle_repository.dart';
import 'package:life_os/features/health/presentation/cycle/cycle_setup_screen.dart';

void main() {
  testWidgets('one action starts with unknown dates and durations', (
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
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('Preencher depois'));
    expect(received, (
      lastStart: null,
      usualCycleDays: null,
      usualPeriodDays: null,
      contraceptiveTracking: false,
    ));
    expect(protection, isFalse);
  });

  testWidgets('optional details keep validation and device protection', (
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
    Future<void> tap(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('Informar agora');
    await tester.enterText(find.byType(TextFormField).first, '11');
    await tap('Começar acompanhamento');
    expect(find.textContaining('Use um número de 1 a 10'), findsOneWidget);
    expect(received, isNull);
    await tester.enterText(find.byType(TextFormField).first, '');
    await tap('Controle de anticoncepcional');
    await tap('Exigir credencial do Android');
    await tap('Começar acompanhamento');
    expect(received, (
      lastStart: null,
      usualCycleDays: null,
      usualPeriodDays: null,
      contraceptiveTracking: true,
    ));
    expect(protection, isTrue);
  });
}
