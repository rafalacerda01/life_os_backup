import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_screen.dart';

void main() {
  testWidgets('catalog remains usable with large text in a narrow window', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        theme: localAppTheme(),
        home: const LocalModuleCatalog(),
        routes: {
          '/health': (_) => const Scaffold(body: Text('Módulo de Saúde')),
        },
      ),
    );
    expect(find.text('Todos os módulos'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Saúde'), 240);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Saúde'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saúde'));
    await tester.pumpAndSettle();
    expect(find.text('Módulo de Saúde'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
