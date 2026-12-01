import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:life_os/features/onboarding/presentation/cosmic_dawn_splash.dart';
import 'package:life_os/features/onboarding/presentation/official_entry_presentation.dart';

void main() {
  const splash = OfficialEntryPresentation.duration;
  const first = Duration(milliseconds: 4999);
  final intro = find.byType(CosmicDawnSplash);
  const shell = MaterialApp(home: Scaffold(body: Text('Sessão admitida')));

  void state(WidgetTester tester, AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  testWidgets('the first frame runs for five seconds and waits for admission', (
    tester,
  ) async {
    final pending = Completer<Widget>();
    state(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(
      FutureBuilder(
        future: pending.future,
        builder: (_, result) => OfficialEntryPresentation(child: result.data),
      ),
    );
    expect(intro, findsOneWidget);
    await tester.pump(first);
    expect(intro, findsOneWidget);
    expect(find.text('Sessão admitida'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(intro, findsOneWidget);
    pending.complete(shell);
    await tester.pump();
    expect(intro, findsNothing);
    expect(find.text('Sessão admitida'), findsOneWidget);
  });

  testWidgets('a real background entry presents again and retains the route', (
    tester,
  ) async {
    state(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(
      OfficialEntryPresentation(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Módulo ativo')),
                  ),
                ),
                child: const Text('Abrir módulo'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(splash);
    await tester.tap(find.text('Abrir módulo'));
    await tester.pumpAndSettle();
    expect(intro, findsNothing);
    expect(find.text('Módulo ativo'), findsOneWidget);
    state(tester, AppLifecycleState.inactive);
    state(tester, AppLifecycleState.hidden);
    state(tester, AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 12));
    state(tester, AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(first);
    expect(intro, findsOneWidget);
    expect(find.text('Módulo ativo'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(intro, findsNothing);
    expect(find.text('Módulo ativo'), findsOneWidget);
  });

  testWidgets(
    'system handoff and focus-only changes do not replay the splash',
    (tester) async {
      state(tester, AppLifecycleState.resumed);
      await tester.pumpWidget(const OfficialEntryPresentation(child: shell));
      await tester.pump(splash);
      final request = Completer<bool>();
      final handoff = LocalSystemHandoff.run(() => request.future);
      state(tester, AppLifecycleState.inactive);
      state(tester, AppLifecycleState.hidden);
      state(tester, AppLifecycleState.paused);
      await tester.pump();
      request.complete(true);
      expect(await handoff, isTrue);
      state(tester, AppLifecycleState.resumed);
      await tester.pump();
      expect(intro, findsNothing);
      state(tester, AppLifecycleState.inactive);
      state(tester, AppLifecycleState.resumed);
      await tester.pump();
      expect(intro, findsNothing);
    },
  );

  testWidgets('startup failure is presented after the same interval', (
    tester,
  ) async {
    state(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(
      const OfficialEntryPresentation(
        child: MaterialApp(
          home: Scaffold(body: Text('Abertura local bloqueada.')),
        ),
      ),
    );
    await tester.pump(first);
    expect(find.text('Abertura local bloqueada.'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Abertura local bloqueada.'), findsOneWidget);
  });

  testWidgets(
    'a native Activity return covers the retained route for five seconds',
    (tester) async {
      state(tester, AppLifecycleState.resumed);
      await tester.pumpWidget(
        const OfficialEntryPresentation(nativeLifecycle: true, child: shell),
      );
      await tester.pump(splash);
      await tester.pump();
      expect(intro, findsNothing);
      Future<void> signal(String method) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'lifeos.official_local_entry',
          const StandardMethodCodec().encodeMethodCall(MethodCall(method)),
          (_) {},
        );
        await tester.pump();
      }

      await signal('background');
      await signal('foreground');
      await tester.pump(first);
      expect(intro, findsOneWidget);
      expect(find.text('Sessão admitida'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Sessão admitida'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
