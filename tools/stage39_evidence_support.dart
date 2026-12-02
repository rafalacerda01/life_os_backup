import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/theme/local_app_theme.dart';

void installEvidence() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final folder = Directory(Platform.environment['LIFE_OS_S39_SHOTS']!);
  folder.createSync(recursive: true);
  goldenFileComparator = LocalFileComparator(
    Uri.file('${folder.parent.path}/evidence_fixture.dart'),
  );
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    final cache = File(Platform.resolvedExecutable).parent.parent.parent.parent;
    final base = '${cache.path}/dart-sdk/bin/resources/devtools/assets/fonts';
    for (final (family, asset) in [
      ('Roboto', '$base/Roboto/Roboto-Regular.ttf'),
      ('MaterialIcons', '$base/MaterialIcons-Regular.otf'),
    ]) {
      final bytes = await File(asset).readAsBytes();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
}

ThemeData evidenceTheme() => localAppTheme(fontFamily: 'Roboto');

Future<void> shot(WidgetTester tester, String name) async {
  await tester.pump();
  expect(tester.takeException(), isNull, reason: name);
  final folder = Directory(Platform.environment['LIFE_OS_S39_SHOTS']!);
  final album = folder.uri.pathSegments.where((part) => part.isNotEmpty).last;
  await expectLater(
    find.byType(Navigator).first,
    matchesGoldenFile('$album/$name.png'),
  );
}
