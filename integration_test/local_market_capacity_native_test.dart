import '../test/helpers/legacy_market_fixture.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' show FrameTiming;

import 'package:drift/drift.dart' show QueryExecutor, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/database_encryption.dart';
import 'package:life_os/core/database/database_provider.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/market/presentation/market_screen.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';
import 'package:life_os/main_local.dart' show localLabChannel;
import 'package:path_provider/path_provider.dart';

QueryExecutor _openEncryptedFixture(File file, String key) {
  return NativeDatabase.createInBackground(
    file,
    setup: (raw) {
      DatabaseEncryptionBootstrap.configureEncryptedConnection(raw, key);
      raw.execute('PRAGMA journal_mode=WAL; PRAGMA foreign_keys=ON;');
    },
  );
}

final class _MarketQueryObserver extends ProviderObserver {
  final started = <String, int>{};
  final active = <String, int>{};

  bool _tracks(String? name) =>
      name == 'marketHistory' || name == 'marketMonthlyReport';

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    final name = context.provider.name;
    if (name == null || !_tracks(name)) return;
    started.update(name, (count) => count + 1, ifAbsent: () => 1);
    active.update(name, (count) => count + 1, ifAbsent: () => 1);
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    final name = context.provider.name;
    if (name == null || !_tracks(name)) return;
    active.update(name, (count) => count - 1, ifAbsent: () => 0);
  }
}

Map<String, int> _sampleStats(Iterable<int> times) {
  final samples = times.toList()..sort();
  if (samples.isEmpty) return const {'count': 0};
  return {
    'count': samples.length,
    'p50Us': samples[(samples.length * .50).ceil() - 1],
    'p95Us': samples[(samples.length * .95).ceil() - 1],
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  final metrics = <String, Object?>{};

  tearDownAll(() async {
    metrics['tests'] = binding.results.map(
      (key, result) => MapEntry(key, result.toString()),
    );
    metrics['failures'] = binding.failureMethodsDetails
        .map((entry) => entry.toString())
        .toList();
    await localLabChannel.invokeMethod<void>('saveReport', jsonEncode(metrics));
  });

  testWidgets(
    'encrypted offline Premium market at full capacity',
    (tester) async {
      final audit = (await localLabChannel.invokeMapMethod<String, Object?>(
        'audit',
      ))!;
      expect(audit['package'], 'com.rafalacerda.lifeos.localdev');
      expect(audit['internetPermission'], false);
      expect(audit['firebaseApps'], 0);
      expect(audit['forbiddenPluginsRegistered'], isEmpty);
      final folder = await (await getTemporaryDirectory()).createTemp(
        'stage33-market-',
      );
      final file = File('${folder.path}/market.sqlite');
      final random = Random.secure();
      final key = List.generate(
        32,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      final db = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-f8af6ef5-637b-4482-9793-78c41ca2beb8',
        ),
        executor: _openEncryptedFixture(file, key),
        readSyntheticPlan: () => PlanLimits.premium,
      );
      await seedLegacyMarketList(db);
      final market = MarketRepository(db);
      final observer = _MarketQueryObserver();
      final repeatedScrolls = <int>[];
      final frameTimes = <FrameTiming>[];
      binding.addTimingsCallback(frameTimes.addAll);
      final now = DateTime.now();
      metrics['rssBeforeBytes'] = ProcessInfo.currentRss;

      Future<T> measure<T>(String name, Future<T> Function() action) async {
        final clock = Stopwatch()..start();
        final result = await action();
        metrics['${name}Us'] = clock.elapsedMicroseconds;
        return result;
      }

      Future<void> ready(Finder finder) async {
        final clock = Stopwatch()..start();
        while (finder.evaluate().isEmpty) {
          if (clock.elapsed > const Duration(seconds: 20))
            fail('Missing ${finder.description}');
          await tester.pump(const Duration(milliseconds: 35));
        }
      }

      try {
        final ids = await measure('fixtures', () async {
          final ids = <int>[MarketRepository.defaultListId];
          for (var list = 1; list < 50; list++) {
            ids.add(await market.createList('Lista de ensaio $list'));
          }
          await db.batch((batch) {
            batch.insertAll(db.marketItems, [
              for (final id in ids)
                for (var item = 0; item < 50; item++)
                  MarketItemsCompanion.insert(
                    name: 'Produto $id-$item',
                    quantity: 1,
                    checked: const Value(false),
                    listId: Value(id),
                    unitPriceCents: const Value(275),
                    position: Value(item),
                  ),
            ]);
            batch.insertAll(db.marketPurchases, [
              for (var month = 11; month >= 0; month--)
                MarketPurchasesCompanion.insert(
                  purchasedAt: DateTime(now.year, now.month - month, 1),
                  totalCents: 1500 + month * 100,
                ),
            ]);
          });
          return ids;
        });
        expect(FileSystemEntity.typeSync(file.path), FileSystemEntityType.file);
        final probe = await file.open();
        try {
          expect(
            ascii.decode(await probe.read(16), allowInvalid: true),
            isNot(startsWith('SQLite format 3')),
          );
        } finally {
          await probe.close();
        }
        metrics['encryptedHeader'] = true;
        final initial = await measure(
          'selectedList',
          () => market.watchList(listId: ids.first).first,
        );
        expect(initial, hasLength(50));
        expect(
          await db
              .customSelect('SELECT COUNT(*) AS n FROM market_items')
              .map((row) => row.read<int>('n'))
              .getSingle(),
          2500,
        );
        await measure(
          'reorder',
          () => market.reorder(
            ids.first,
            initial.reversed.map((row) => row.id).toList(),
          ),
        );
        expect(
          (await market.watchList(listId: ids.first).first).first.id,
          initial.last.id,
        );
        final month = await measure(
          'monthlyAggregation',
          () => market.watchMonthlyReport(now, 12).first,
        );
        expect(month.purchases, 12);
        expect(month.months.last.cents, 1500);
        await initializeDateFormatting('pt_BR');

        await measure('marketFirstContent', () async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [databaseProvider.overrideWithValue(db)],
              observers: [observer],
              child: const MaterialApp(
                locale: Locale('pt', 'BR'),
                supportedLocales: [Locale('pt', 'BR')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: MarketScreen(),
              ),
            ),
          );
          await ready(find.text('Listas 50/50 · Itens 50/50'));
        });
        expect(observer.started, isEmpty);
        final firstSwitchedItem = find.text('Produto ${ids[1]}-0');
        expect(firstSwitchedItem, findsNothing);
        await measure('switchList', () async {
          await tester.tap(find.byType(DropdownButton<int>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Lista de ensaio 1').last);
          await ready(firstSwitchedItem);
        });
        expect(find.text('Produto ${ids.first}-49'), findsNothing);

        metrics['activeLists'] = ids.length;
        metrics['individualItems'] = 2500;
        await tester.pumpAndSettle();
        final list = find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .hitTestable();
        expect(list, findsOneWidget);
        await tester.pump(const Duration(milliseconds: 500));
        frameTimes.clear();
        for (var repeat = 0; repeat < 4; repeat++) {
          final scroll = Stopwatch()..start();
          await tester.drag(list, const Offset(0, -340));
          await tester.pumpAndSettle();
          await tester.drag(list, const Offset(0, 340));
          await tester.pumpAndSettle();
          repeatedScrolls.add(scroll.elapsedMicroseconds);
        }
        expect(observer.started, isEmpty);
        final receipts = await market.watchHistory().first;
        expect(receipts, hasLength(12));
        expect(receipts.first.purchase.totalCents, 1500);
        final latestReceipt = find.byKey(
          ValueKey('market-purchase-${receipts.first.purchase.id}'),
        );
        await measure('historyFirstContent', () async {
          await tester.tap(find.text('Histórico'));
          await ready(latestReceipt);
        });
        expect(observer.started['marketHistory'], 1);
        expect(observer.started['marketMonthlyReport'], isNull);
        expect(
          find.descendant(
            of: latestReceipt,
            matching: find.textContaining('15,00'),
          ),
          findsOneWidget,
        );
        await measure('chartFirstContent', () async {
          await tester.tap(find.text('Gráficos'));
          await ready(find.text('Gasto neste mês'));
        });
        expect(find.textContaining('15,00'), findsWidgets);
        await tester.pumpAndSettle();
        expect(observer.started['marketMonthlyReport'], 1);
        expect(observer.active['marketHistory'] ?? 0, 0);
        final monthLabel = DateFormat('MMM yyyy', 'pt_BR').format(now);
        final currentBar = find.byWidgetPredicate(
          (widget) =>
              widget is LinearProgressIndicator &&
              widget.semanticsLabel == 'Gasto em $monthLabel',
        );
        final chartScroll = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .hitTestable();
        await measure('chartBarVisible', () async {
          await tester.scrollUntilVisible(
            currentBar,
            180,
            scrollable: chartScroll,
          );
          expect(
            tester.getRect(currentBar).overlaps(tester.getRect(chartScroll)),
            isTrue,
          );
        });
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 600));
        final sample =
            frameTimes.map((frame) => frame.totalSpan.inMicroseconds).toList()
              ..sort();
        metrics.addAll({
          'runtime': Platform.operatingSystemVersion,
          'recentAndroidFrames': sample.length,
          'frameP95Us': sample.isEmpty
              ? null
              : sample[(sample.length * .95).ceil() - 1],
          'framesOver16ms': sample.where((duration) => duration > 16667).length,
          'scrollRoundTrip': _sampleStats(repeatedScrolls),
          'frameTotal': _sampleStats(sample),
          'frameBuild': _sampleStats(
            frameTimes.map((frame) => frame.buildDuration.inMicroseconds),
          ),
          'frameRaster': _sampleStats(
            frameTimes.map((frame) => frame.rasterDuration.inMicroseconds),
          ),
          'insightsSubscriptions': observer.started,
          'rssAfterRepeatedOperationsBytes': ProcessInfo.currentRss,
        });
      } finally {
        binding.removeTimingsCallback(frameTimes.addAll);
        await tester.pumpWidget(const SizedBox());
        await db.close();
      }
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
