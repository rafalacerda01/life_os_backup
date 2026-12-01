import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/theme/local_app_theme.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';
import 'package:life_os/features/settings/presentation/local_support_screen.dart';

void main() {
  testWidgets(
    'support passes a fixed purpose and offers copy when mail is unavailable',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('lifeos.official_local_candidate');
      final methods = <MethodCall>[];
      final clipboard = <Object?>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        methods.add(call);
        return false;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') clipboard.add(call.arguments);
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
      await tester.pumpWidget(
        MaterialApp(theme: localAppTheme(), home: const LocalSupportScreen()),
      );
      expect(methods, isEmpty);
      await tester.tap(find.text('Relatar um problema'));
      await tester.pumpAndSettle();
      expect(methods.single.method, 'composeSupportEmail');
      expect(methods.single.arguments, 'problem');
      expect(
        find.textContaining('Aplicativo de e-mail indisponível'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sugerir uma melhoria'));
      await tester.pumpAndSettle();
      expect(methods.last.arguments, 'suggestion');
      await tester.tap(find.text('Copiar e-mail'));
      await tester.pumpAndSettle();
      expect(clipboard.single, {'text': LocalSupportScreen.email});
    },
  );

  testWidgets(
    'privacy explains local loss and distinguishes the Android action',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: localAppTheme().copyWith(platform: TargetPlatform.android),
          home: const LocalPrivacyScreen(),
        ),
      );
      expect(find.text('Privacidade e dados'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('sem sincronização remota ou backup em nuvem'),
        220,
      );
      await tester.scrollUntilVisible(
        find.text('Abrir Ajustes do Android'),
        220,
      );
      await tester.ensureVisible(find.text('Abrir Ajustes do Android'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir Ajustes do Android'));
      await tester.pumpAndSettle();
      expect(find.text('Abrir Ajustes do Android?'), findsOneWidget);
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      expect(find.text('Abrir Ajustes do Android?'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
