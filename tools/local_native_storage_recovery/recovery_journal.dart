import 'dart:convert';
import 'dart:io';

import 'uid_migration_preparation.dart';

/// Same-device recovery in the synthetic Android toolkit. The caller owns
/// the directory and the test issuer. Nothing here is an app entrypoint.
final class RecoveryJournal {
  const RecoveryJournal(this.directory, this.issuer, this.binding);

  final Directory directory;
  final String issuer;
  final Map<String, Object?> binding;

  File record(String name) {
    if (name != 'backup' && name != 'ready') {
      throw StateError('RECOVERY_RECORD_KIND');
    }
    return File('${directory.path}/$name.json');
  }

  File _pending(String name) => File('${record(name).path}.pending');

  Future<void> publish(
    String name,
    Map<String, Object?> evidence, {
    required Future<void> Function() syncDirectory,
    Future<void> Function()? beforeRename,
  }) async {
    final finalFile = record(name);
    final pending = _pending(name);
    if (await FileSystemEntity.type(finalFile.path, followLinks: false) !=
            FileSystemEntityType.notFound ||
        await FileSystemEntity.type(pending.path, followLinks: false) !=
            FileSystemEntityType.notFound) {
      throw StateError('RECOVERY_RECORD_EXISTS');
    }
    await pending.create(exclusive: true);
    await pending.writeAsString(
      jsonEncode(
        FixtureCustody.issue({
          'version': 1,
          'kind': name,
          'binding': binding,
          'evidence': evidence,
        }, issuer),
      ),
      flush: true,
    );
    await syncDirectory();
    await beforeRename?.call();
    await pending.rename(finalFile.path);
    await syncDirectory();
  }

  Future<Map<String, Object?>> read(String name) async {
    final finalFile = record(name);
    if (await FileSystemEntity.type(_pending(name).path, followLinks: false) !=
            FileSystemEntityType.notFound ||
        await FileSystemEntity.type(finalFile.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw StateError('RECOVERY_RECORD_UNPUBLISHED');
    }
    if (await finalFile.length() > 128 * 1024) {
      throw StateError('RECOVERY_RECORD_INVALID');
    }
    final payload = FixtureCustody.authenticatedPayload(
      jsonDecode(await finalFile.readAsString()),
      issuer,
    );
    final Object? claims = jsonDecode(payload);
    if (claims is! Map<String, Object?> ||
        claims.length != 4 ||
        claims['version'] != 1 ||
        claims['kind'] != name ||
        jsonEncode(claims['binding']) != jsonEncode(binding) ||
        claims['evidence'] is! Map<String, Object?>) {
      throw StateError('RECOVERY_RECORD_BINDING_MISMATCH');
    }
    return claims['evidence']! as Map<String, Object?>;
  }
}
