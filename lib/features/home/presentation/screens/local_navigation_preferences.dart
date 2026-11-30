import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'local_module.dart';

class LocalNavigationStore {
  LocalNavigationStore(
    LocalDatabaseIdentity identity, {
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? _defaultStorage,
       _key = 'life_os_local_navigation_v1_${identity.namespace}' {
    if (!identity.isLocalInstallation)
      throw ArgumentError('LOCAL_PROFILE_IDENTITY_REQUIRED');
  }

  static const _defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
      migrateOnAlgorithmChange: false,
    ),
  );

  final FlutterSecureStorage _storage;
  final String _key;

  static List<LocalModule> decode(String? stored) {
    if (stored == null) return LocalModule.defaults;
    try {
      final value = jsonDecode(stored);
      if (value is Map && value['v'] == 1 && value['shortcuts'] is List) {
        final items = value['shortcuts'] as List;
        final cleaned = LocalModule.shortcuts(items);
        return cleaned.isEmpty && items.isNotEmpty
            ? LocalModule.defaults
            : cleaned;
      }
    } on FormatException {
      // Recovery affects appearance only. The profile and its locks retain their own store.
    }
    return LocalModule.defaults;
  }

  Future<List<LocalModule>> read() async =>
      decode(await _storage.read(key: _key));

  Future<void> write(List<LocalModule> modules) async {
    final keys = modules.map((module) => module.name).toList();
    if (keys.length > 4 || LocalModule.shortcuts(keys).length != keys.length) {
      throw ArgumentError('LOCAL_NAVIGATION_SHORTCUTS_INVALID');
    }
    final encoded = jsonEncode({'v': 1, 'shortcuts': keys});
    await _storage.write(key: _key, value: encoded);
    if (await _storage.read(key: _key) != encoded)
      throw StateError('LOCAL_NAVIGATION_NOT_PERSISTED');
  }
}

final localNavigationStoreProvider = Provider<LocalNavigationStore>((ref) {
  final db = ref.watch(databaseProvider);
  if (!db.isLocalOnly) throw StateError('LOCAL_PROFILE_REQUIRED');
  return LocalNavigationStore(db.identity!);
});

final localNavigationProvider =
    AsyncNotifierProvider<LocalNavigationController, List<LocalModule>>(
      LocalNavigationController.new,
    );

class LocalNavigationController extends AsyncNotifier<List<LocalModule>> {
  bool _saving = false;

  @override
  Future<List<LocalModule>> build() =>
      ref.watch(localNavigationStoreProvider).read();

  Future<void> save(List<LocalModule> shortcuts) async {
    if (_saving) throw StateError('LOCAL_NAVIGATION_WRITE_IN_PROGRESS');
    _saving = true;
    final store = ref.read(localNavigationStoreProvider);
    try {
      await store.write(shortcuts);
      if (ref.mounted &&
          identical(store, ref.read(localNavigationStoreProvider))) {
        state = AsyncData(List.unmodifiable(shortcuts));
      }
    } finally {
      _saving = false;
    }
  }
}
