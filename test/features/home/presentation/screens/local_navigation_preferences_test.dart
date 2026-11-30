import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/home/presentation/screens/local_module.dart';
import 'package:life_os/features/home/presentation/screens/local_navigation_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('restores valid shortcuts in order and recovers old preferences', () {
    expect(LocalNavigationStore.decode('obsolete'), LocalModule.defaults);
    expect(
      LocalNavigationStore.decode('{"v":1,"shortcuts":["home"]}'),
      LocalModule.defaults,
    );
    expect(LocalNavigationStore.decode('{"v":1,"shortcuts":[]}'), isEmpty);
    expect(
      LocalNavigationStore.decode(
        '{"v":1,"shortcuts":["health","home","health","removed","study","market","goals","tasks"]}',
      ),
      [
        LocalModule.health,
        LocalModule.study,
        LocalModule.market,
        LocalModule.goals,
      ],
    );
  });

  test(
    'writes to the installation namespace and rejects invalid selections',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final first = LocalDatabaseIdentity(
        'local-v1-123e4567-e89b-42d3-a456-426614174000',
      );
      final second = LocalDatabaseIdentity(
        'local-v1-123e4567-e89b-42d3-a456-426614174001',
      );
      final store = LocalNavigationStore(first);
      await store.write([LocalModule.study, LocalModule.health]);
      expect(await LocalNavigationStore(first).read(), [
        LocalModule.study,
        LocalModule.health,
      ]);
      expect(await LocalNavigationStore(second).read(), LocalModule.defaults);
      await expectLater(store.write([LocalModule.home]), throwsArgumentError);
      await expectLater(
        store.write([LocalModule.focus, LocalModule.focus]),
        throwsArgumentError,
      );
      await store.write([]);
      expect(await LocalNavigationStore(first).read(), isEmpty);
    },
  );
}
