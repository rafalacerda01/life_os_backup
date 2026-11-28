import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/onboarding/presentation/cosmic_dawn_splash.dart';

void main() {
  test('limites de cada atmosfera e meia-noite no horário local', () {
    const periods = <(int, int, CosmicAtmosphere)>[
      (0, 0, CosmicAtmosphere.night),
      (4, 59, CosmicAtmosphere.night),
      (5, 0, CosmicAtmosphere.morning),
      (11, 59, CosmicAtmosphere.morning),
      (12, 0, CosmicAtmosphere.afternoon),
      (17, 29, CosmicAtmosphere.afternoon),
      (17, 30, CosmicAtmosphere.evening),
      (19, 29, CosmicAtmosphere.evening),
      (19, 30, CosmicAtmosphere.night),
      (23, 59, CosmicAtmosphere.night),
    ];
    for (final (hour, minute, expected) in periods) {
      expect(
        CosmicAtmosphere.forLocalTime(DateTime(2026, 11, 28, hour, minute)),
        expected,
      );
    }
  });

  testWidgets('movimento reduzido e texto ampliado mantêm a marca legível', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 520));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
        home: CosmicDawnSplash(now: () => DateTime(2026, 11, 28, 6)),
      ),
    );
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Seu sistema. Sua vida. Seu melhor.'), findsOneWidget);
    expect(find.text('Um novo dia.\nNovas possibilidades.'), findsOneWidget);
    expect(find.text('Preparando ambiente seguro'), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(
      (logo.image as AssetImage).assetName,
      'assets/branding/life_os_mark.png',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tela pode sair antes do fim dos efeitos', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CosmicDawnSplash(now: () => DateTime(2026, 11, 28, 12)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 65));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: Text('Pronto')));
    await tester.pump();
    expect(find.text('Pronto'), findsOneWidget);
    expect(find.byType(CosmicDawnSplash), findsNothing);
    expect(tester.takeException(), isNull);
  });

  final captureDirectory = Platform.environment['LIFE_OS_SPLASH_CAPTURES'];
  final captureFont = Platform.environment['LIFE_OS_SPLASH_PREVIEW_FONT'];
  if (captureDirectory != null && captureFont != null) {
    testWidgets('gera renderizações locais das quatro atmosferas', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final font = FontLoader('SplashPreviewRoboto')
          ..addFont(File(captureFont).readAsBytes().then(ByteData.sublistView));
        await font.load();
      });
      final directory = Directory(captureDirectory);
      final repaint = GlobalKey();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final (hour, name) in [
        (8, 'manha'),
        (14, 'tarde'),
        (18, 'entardecer'),
        (22, 'noite'),
      ]) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: repaint,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                brightness: Brightness.dark,
                fontFamily: 'SplashPreviewRoboto',
              ),
              home: CosmicDawnSplash(
                key: ValueKey(hour),
                now: () => DateTime(2026, 11, 28, hour),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 850));
        await tester.runAsync(() async {
          final boundary =
              repaint.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final picture = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await picture.toByteData(
            format: ui.ImageByteFormat.png,
          );
          picture.dispose();
          await File(
            '${directory.path}/cosmic-dawn-$name.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });
  }
}
