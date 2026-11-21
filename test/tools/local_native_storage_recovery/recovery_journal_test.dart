import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tools/local_native_storage_recovery/recovery_journal.dart';

final _issuer = base64UrlEncode(List.filled(32, 71));
const _binding = {'package': 'synthetic', 'uid': 'fixture-a'};

Matcher _declines(String tag) =>
    throwsA(isA<StateError>().having((error) => error.message, 'reason', tag));

void main() {
  late Directory directory;
  late RecoveryJournal writer;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'lifeos-stage27-synthetic-',
    );
    writer = RecoveryJournal(directory, _issuer, _binding);
  });
  tearDown(() => directory.delete(recursive: true));

  test('a staged receipt remains unpublished after interruption', () async {
    var synced = 0;
    await expectLater(
      writer.publish(
        'ready',
        {'destination': 'fixture'},
        syncDirectory: () async {
          synced++;
        },
        beforeRename: () async {
          expect(synced, 1);
          expect(await writer.record('ready').exists(), false);
          await expectLater(
            writer.read('ready'),
            _declines('RECOVERY_RECORD_UNPUBLISHED'),
          );
          throw StateError('SYNTHETIC_PROCESS_INTERRUPT');
        },
      ),
      _declines('SYNTHETIC_PROCESS_INTERRUPT'),
    );
    await expectLater(
      writer.read('ready'),
      _declines('RECOVERY_RECORD_UNPUBLISHED'),
    );
    await expectLater(
      writer.publish('ready', {}, syncDirectory: () async {}),
      _declines('RECOVERY_RECORD_EXISTS'),
    );
  });

  test('a committed receipt cannot be overwritten or substituted', () async {
    var synced = 0;
    await writer.publish(
      'ready',
      {'namespace': 'fixture'},
      syncDirectory: () async {
        synced++;
      },
    );
    expect(synced, 2);
    expect(await writer.read('ready'), {'namespace': 'fixture'});
    await expectLater(
      writer.publish('ready', {}, syncDirectory: () async {}),
      _declines('RECOVERY_RECORD_EXISTS'),
    );
    final unrelated = RecoveryJournal(directory, _issuer, {
      'package': 'synthetic',
      'uid': 'fixture-b',
    });
    await expectLater(
      unrelated.read('ready'),
      _declines('RECOVERY_RECORD_BINDING_MISMATCH'),
    );
    final payload =
        jsonDecode(await writer.record('ready').readAsString()) as Map;
    payload['payload'] = (payload['payload'] as String).replaceFirst(
      'fixture-a',
      'fixture-b',
    );
    await writer.record('ready').writeAsString(jsonEncode(payload));
    await expectLater(
      writer.read('ready'),
      _declines('CUSTODY_SIGNATURE_INVALID'),
    );
  });
}
