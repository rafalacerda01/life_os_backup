import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import 'package:life_os/features/dashboard/data/models/dashboard_model.dart';
import 'package:life_os/features/home/presentation/providers/home_provider.dart';
import 'package:life_os/features/home/presentation/screens/home_screen.dart';
import 'package:life_os/features/notifications/presentation/local_inbox_provider.dart';
import 'package:life_os/features/settings/data/local_profile_settings.dart';
import 'package:life_os/features/settings/presentation/local_profile_screen.dart';
import 'package:life_os/main.dart' as official;

import '../../../core/db/fake_secure_storage.dart';

void main() {
  final identity = LocalDatabaseIdentity(
    'local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd9287991',
  );
  final other = LocalDatabaseIdentity(
    'local-v1-d2b5d1c0-3ec9-43e2-b8ae-798cd9287992',
  );

  testWidgets(
    'official entry presents a generic refusal on an unsupported host',
    (tester) async {
      official.main();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('Abertura local bloqueada.'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(
        find.textContaining('OFFICIAL_LOCAL_ANDROID_HOST_REQUIRED'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'settings failure keeps private content out of focus and semantics',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final storage = FakeSecureStorage();
      final store = LocalProfileSettingsStore(identity, storage: storage);
      await store.write(
        const LocalProfileSettings(displayName: 'Perfil sintético'),
      );
      final protectedValues = Map.of(storage.values);
      final markers = [
        'sintetico-stack-frame',
        'sintetico-token-opaco',
        'sintetico-alias-chave',
        'sintetico-caminho-interno',
        other.uid,
      ];
      storage.beforeRead = (_) async => throw StateError(markers.join(' / '));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localProfileSettingsStoreProvider.overrideWithValue(store),
          ],
          child: MaterialApp(
            builder: (context, child) => LocalProfileAppLock(child: child!),
            home: const Scaffold(body: Text('Painel privado da bancada')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Não foi possível abrir as configurações locais.'),
        findsOneWidget,
      );
      expect(
        find.text('Painel privado da bancada').hitTestable(),
        findsNothing,
      );
      expect(find.bySemanticsLabel('Painel privado da bancada'), findsNothing);
      for (final marker in markers) {
        expect(find.textContaining(marker), findsNothing);
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(marker))),
          findsNothing,
        );
      }
      expect(storage.values, protectedValues);
      expect(storage.deletes, isEmpty);
      expect(tester.takeException(), isNull);
      semantics.dispose();

      storage.beforeRead = null;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(
        find.text('Painel privado da bancada').hitTestable(),
        findsOneWidget,
      );
    },
  );

  for (final stored in ['absent', 'blank-legacy']) {
    testWidgets('Home uses a local label for a $stored display name', (
      tester,
    ) async {
      await initializeDateFormatting('pt_BR');
      final storage = FakeSecureStorage();
      final localStore = LocalProfileSettingsStore(identity, storage: storage);
      final otherStore = LocalProfileSettingsStore(other, storage: storage);
      if (stored == 'blank-legacy') {
        await localStore.write(const LocalProfileSettings());
        storage.values[storage.values.keys.single] =
            '{"v":1,"displayName":"","requireDeviceUnlock":false}';
      }
      await otherStore.write(
        const LocalProfileSettings(displayName: 'Outra instalação'),
      );
      final previous = Map.of(storage.values);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRuntimeModeProvider.overrideWithValue(AppRuntimeMode.localFirst),
            localProfileSettingsStoreProvider.overrideWithValue(localStore),
            localUnreadNotificationsProvider.overrideWith((ref) => 0),
            homeStateProvider.overrideWithValue(
              HomeStateData(
                dashboard: const DashboardModel(
                  productivityScore: 0,
                  healthScore: 0,
                  financialScore: 0,
                  studyStreak: 0,
                  studyReviewQueue: 0,
                  studyProgress: 0,
                  activeMedications: 0,
                  transactionsCount: 0,
                  financeBalance: 0,
                ),
                completedHabitsToday: 0,
                totalHabits: 0,
                nextExam: null,
                medicationCount: 0,
              ),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: HomeScreen(now: () => DateTime(2026, 12, 2, 10)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Perfil local'), findsOneWidget);
      expect(find.textContaining('Outra instalação'), findsNothing);
      expect(find.textContaining(identity.uid), findsNothing);
      expect(storage.values, previous);
      expect(storage.deletes, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
