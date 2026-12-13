import '../../../helpers/legacy_market_fixture.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/core/database/app_database.dart';
import 'package:life_os/core/database/local_database_identity.dart';
import 'package:life_os/features/finance/data/repositories/finance_repository.dart';
import 'package:life_os/features/goals/data/models/local/repositories/goal_repository.dart';
import 'package:life_os/features/habits/data/repositories/habits_repository.dart';
import 'package:life_os/features/health/data/repositories/health_repository.dart';
import 'package:life_os/features/market/data/market_repository.dart';
import 'package:life_os/features/premium/commercial/authority.dart';
import 'package:life_os/features/premium/commercial/checkout.dart';
import 'package:life_os/features/premium/commercial/commercial_client.dart';
import 'package:life_os/features/premium/commercial/receipt.dart';
import 'package:life_os/features/premium/data/services/google_play_billing_client.dart';
import 'package:life_os/features/premium/domain/services/quota_service.dart';
import 'package:life_os/features/study/data/study_repository.dart';
import 'package:life_os/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:pointycastle/export.dart';

class MemoryReceiptStore implements CommercialReceiptStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String text) async {
    value = text;
  }
}

List<int> _coordinate(BigInt value) => List.generate(
  32,
  (index) => ((value >> (8 * (31 - index))) & BigInt.from(255)).toInt(),
);
String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

class FixtureKey implements InstallationProof {
  FixtureKey() {
    final generator = ECKeyGenerator()
      ..init(
        ParametersWithRandom(
          ECKeyGeneratorParameters(ECCurve_prime256v1()),
          FortunaRandom()..seed(
            KeyParameter(Uint8List.fromList(List.generate(32, (i) => i + 1))),
          ),
        ),
      );
    final pair = generator.generateKeyPair();
    _private = pair.privateKey;
    final point = pair.publicKey.Q!;
    jwk = {
      'kty': 'EC',
      'crv': 'P-256',
      'x': _b64(_coordinate(point.x!.toBigInteger()!)),
      'y': _b64(_coordinate(point.y!.toBigInteger()!)),
    };
  }
  late final ECPrivateKey _private;
  late final Map<String, String> jwk;
  @override
  Future<Map<String, String>> publicKey() async => jwk;
  @override
  Future<String> sign(String challenge) async {
    final signer = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(true, PrivateKeyParameter<ECPrivateKey>(_private));
    final signature =
        signer.generateSignature(Uint8List.fromList(utf8.encode(challenge)))
            as ECSignature;
    return _b64([..._coordinate(signature.r), ..._coordinate(signature.s)]);
  }
}

class FixtureBilling implements GooglePlayBillingClient {
  final updates = StreamController<List<PlayStorePurchase>>.broadcast();
  int clientAcknowledgements = 0;
  String? selectedPlan;
  List<PlayStorePurchase> restored = [];
  @override
  Stream<List<PlayStorePurchase>> get purchaseStream => updates.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<List<PlayStoreOffer>> queryOffers(Set<String> productIds) async => [
    for (final (plan, price, cents) in [
      ('monthly', 'R\$ 19,90', 19.9),
      ('annual', 'R\$ 179,90', 179.9),
    ])
      PlayStoreOffer(
        productId: productIds.single,
        basePlanId: plan,
        offerId: null,
        offerToken: 'fixture-$plan',
        formattedPrice: price,
        rawPrice: cents,
        currencyCode: 'BRL',
        nativeProduct: plan,
      ),
  ];
  @override
  Future<bool> buy(PlayStoreOffer offer, String applicationUserName) async {
    selectedPlan = offer.basePlanId;
    return true;
  }

  @override
  Future<void> completePurchase(PlayStorePurchase purchase) async {
    clientAcknowledgements++;
  }

  @override
  Future<List<PlayStorePurchase>> queryPastPurchases(
    String applicationUserName,
  ) async => restored;
  void emit(PlayPurchaseState state, String token, String product) =>
      updates.add([
        PlayStorePurchase(
          state: state,
          productId: product,
          purchaseToken: token,
          obfuscatedAccountId: null,
          pendingCompletePurchase: true,
          isGooglePlay: true,
          nativePurchase: Object(),
        ),
      ]);
}

Future<String> fixtureReceipt(
  FixtureKey issuer,
  String fingerprint,
  int issuedAt, {
  int? expiry,
  int revision = 1,
  Map<String, Object> claims = const {},
  String algorithm = 'ES256',
}) async {
  final commercialEnd =
      expiry ?? issuedAt + const Duration(days: 365).inMilliseconds;
  final cap = issuedAt + receiptLifetime.inMilliseconds;
  final header = _b64(
    utf8.encode(
      jsonEncode({
        'alg': algorithm,
        'typ': 'lifeos-lab+jwt',
        'kid': 'synthetic-authority',
      }),
    ),
  );
  final payload = _b64(
    utf8.encode(
      jsonEncode({
        'iss': 'life-os-commercial-synthetic-lab',
        'aud': 'life-os-android-commercial-lab',
        'version': 1,
        'entitlementId': 'fixture-entitlement',
        'packageName': commercialPackage,
        'product': 'lab.lifeos.premium',
        'plan': 'annual',
        'installation': fingerprint,
        'state': 'ACTIVE',
        'revision': revision,
        'jti': 'fixture-receipt',
        'issuedAt': issuedAt,
        'commercialEntitlementExpiresAt': commercialEnd,
        'offlineExpiresAt': commercialEnd < cap ? commercialEnd : cap,
        ...claims,
      }),
    ),
  );
  final input = '$header.$payload';
  return '$input.${await issuer.sign(input)}';
}

void main() {
  test(
    'cached refresh re-anchors an exact receipt only with a fresh challenge',
    () async {
      final key = FixtureKey();
      final fingerprint = installationFingerprint(key.jwk);
      final store = MemoryReceiptStore();
      const issued = 1796650000000;
      const bootWall = issued + 600000;
      const challengeLifetimeMs = 120000;
      const end = issued + 900000;
      var time = const CommercialTime(wall: issued, elapsed: 1000, boot: 7);
      final authority = PremiumAuthority(
        verifier: ReceiptVerifier.synthetic({
          'synthetic-authority': ReceiptKey(x: key.jwk['x']!, y: key.jwk['y']!),
        }),
        installationFingerprint: fingerprint,
        store: store,
        time: () => time,
      );
      addTearDown(authority.close);
      await authority.load();
      final receipt = await fixtureReceipt(
        key,
        fingerprint,
        issued,
        expiry: end,
      );
      expect(await authority.apply(ReceiptDecision(receipt)), isTrue);
      time = const CommercialTime(wall: bootWall, elapsed: 50, boot: 8);
      expect(authority.plan, isNull);
      expect(await authority.apply(ReceiptDecision(receipt)), isFalse);

      var expiry = issued + challengeLifetimeMs;
      var returnedReceipt = receipt;
      final client = CommercialClient(
        installation: key,
        transport: (path, _) async {
          if (path.endsWith('/installations')) {
            return (
              status: 201,
              body: {'installationId': 'fixture-installation'},
            );
          }
          if (path.endsWith('/challenges')) {
            return (
              status: 200,
              body: {'nonce': 'fixture-challenge', 'expires': expiry},
            );
          }
          return (
            status: 200,
            body: {
              'status': 'unchanged',
              'entitlementId': 'fixture-entitlement',
              'authorization': returnedReceipt,
            },
          );
        },
      );
      Future<bool> refresh() async {
        final result = await client.submit(
          PurchaseOperation.refresh,
          'fixture-entitlement',
        );
        return authority.apply(result.decision!);
      }

      expect(await refresh(), isFalse);
      expiry = bootWall + challengeLifetimeMs;
      returnedReceipt = await fixtureReceipt(
        key,
        fingerprint,
        issued,
        expiry: end,
        claims: {'jti': 'different-receipt'},
      );
      expect(await refresh(), isFalse);
      returnedReceipt = receipt;
      expect(await refresh(), isTrue);
      expect(authority.plan, CommercialPlan.annual);
      final stored = jsonDecode(store.value!) as Map<String, dynamic>;
      expect(stored['token'], receipt);
      expect(stored['issued'], issued);
      expect(stored['boot'], 8);
      time = const CommercialTime(wall: end, elapsed: 300050, boot: 8);
      expect(authority.plan, isNull);
    },
  );

  test(
    'ES256 requires trusted domain, catalog, key, algorithm and installation',
    () async {
      final issuer = FixtureKey();
      final key = ReceiptKey(x: issuer.jwk['x']!, y: issuer.jwk['y']!);
      final verifier = ReceiptVerifier.synthetic({'synthetic-authority': key});
      final fingerprint = installationFingerprint(issuer.jwk);
      const origin = 1796650000000;
      final good = await fixtureReceipt(issuer, fingerprint, origin);
      expect(verifier.verify(good, fingerprint)?.plan, CommercialPlan.annual);
      for (final bad in [
        {'iss': 'another-issuer'},
        {'aud': 'another-audience'},
        {'packageName': 'another.package'},
        {'product': 'another.product'},
        {'plan': 'unknown'},
        {'installation': 'another-device'},
        {'offlineExpiresAt': origin + const Duration(days: 31).inMilliseconds},
        {'state': 'REVOKED'},
      ]) {
        expect(
          verifier.verify(
            await fixtureReceipt(issuer, fingerprint, origin, claims: bad),
            fingerprint,
          ),
          isNull,
        );
      }
      expect(
        verifier.verify(
          await fixtureReceipt(issuer, fingerprint, origin, algorithm: 'none'),
          fingerprint,
        ),
        isNull,
      );
      expect(verifier.verify('$good=', fingerprint), isNull);
      expect(ReceiptVerifier.synthetic({}).verify(good, fingerprint), isNull);
      final rotated = ReceiptVerifier.synthetic({
        'synthetic-authority': key,
        'another-rotating-key': key,
      });
      expect(rotated.verify(good, fingerprint), isNotNull);
      expect(
        ReceiptVerifier(
          issuer: 'production',
          audience: 'production',
          type: 'lifeos-prod+jwt',
          product: 'official.premium',
          keys: {'synthetic-authority': key},
        ).verify(good, fingerprint),
        isNull,
      );
    },
  );

  test(
    'offline expiration, failed refresh, exact boundary, reboot and rollback preserve limits',
    () async {
      final issuer = FixtureKey();
      final verifier = ReceiptVerifier.synthetic({
        'synthetic-authority': ReceiptKey(
          x: issuer.jwk['x']!,
          y: issuer.jwk['y']!,
        ),
      });
      final fingerprint = installationFingerprint(issuer.jwk);
      final store = MemoryReceiptStore();
      final issued = DateTime.utc(2026, 12, 8).millisecondsSinceEpoch;
      var time = CommercialTime(wall: issued, elapsed: 1000, boot: 14);
      PremiumAuthority make() => PremiumAuthority(
        verifier: verifier,
        installationFingerprint: fingerprint,
        store: store,
        time: () => time,
      );
      final authority = make();
      addTearDown(authority.close);
      await authority.load();
      expect(authority.plan, isNull);
      final receipt = await fixtureReceipt(issuer, fingerprint, issued);
      expect(await authority.apply(ReceiptDecision(receipt)), true);
      var attempts = 0;
      Future<CommercialDecision?> temporarilyUnavailable(String _) async {
        attempts++;
        throw const CommercialUnavailable();
      }

      await authority.opportunity(temporarilyUnavailable);
      expect(attempts, 0);
      final refresh = refreshInterval.inMilliseconds;
      time = CommercialTime(
        wall: issued + refresh,
        elapsed: 1000 + refresh,
        boot: 14,
      );
      await Future.wait([
        authority.opportunity(temporarilyUnavailable),
        authority.opportunity(temporarilyUnavailable),
      ]);
      expect(attempts, 1);
      expect(authority.plan, CommercialPlan.annual);
      await authority.opportunity(temporarilyUnavailable);
      expect(attempts, 1);
      final end = receiptLifetime.inMilliseconds;
      time = CommercialTime(
        wall: issued + end - 1,
        elapsed: 999 + end,
        boot: 14,
      );
      expect(authority.plan, CommercialPlan.annual);
      time = CommercialTime(wall: issued + end, elapsed: 1000 + end, boot: 14);
      expect(authority.plan, isNull);

      final beforeReboot = make();
      addTearDown(beforeReboot.close);
      time = CommercialTime(
        wall: issued + refresh,
        elapsed: 1000 + refresh,
        boot: 14,
      );
      await beforeReboot.load();
      expect(beforeReboot.plan, CommercialPlan.annual);
      time = CommercialTime(wall: issued + refresh, elapsed: 2000, boot: 15);
      expect(beforeReboot.plan, isNull);
      expect(await beforeReboot.apply(ReceiptDecision(receipt)), false);
      final updated = await fixtureReceipt(
        issuer,
        fingerprint,
        time.wall,
        revision: 2,
      );
      expect(await beforeReboot.apply(ReceiptDecision(updated)), true);
      time = CommercialTime(
        wall: time.wall - const Duration(days: 1).inMilliseconds,
        elapsed: 2010,
        boot: 15,
      );
      expect(beforeReboot.plan, isNull);
      expect(await beforeReboot.apply(ReceiptDecision(receipt)), false);
      await beforeReboot.apply(
        const WithdrawnDecision('fixture-entitlement', 3),
      );
      expect(await beforeReboot.apply(ReceiptDecision(updated)), false);
      store.value = 'metadata corrompida';
      final broken = make();
      addTearDown(broken.close);
      await broken.load();
      expect(broken.plan, isNull);
    },
  );

  final fixture = Platform.environment['LIFE_OS_STAGE45_NODE_FIXTURE'];
  test(
    'Flutter, loopback Node, SQLite and ES256 exercise the complete commercial contract',
    () async {
      final node = await Process.start('node', [fixture!]);
      final lines = StreamIterator(
        node.stdout.transform(utf8.decoder).transform(const LineSplitter()),
      );
      addTearDown(() async {
        node.stdin.writeln('close');
        await node.stdin.flush();
        await node.exitCode.timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            node.kill();
            return 1;
          },
        );
        await lines.cancel();
      });
      Future<Map<String, dynamic>> readLine() async {
        if (!await lines.moveNext().timeout(const Duration(seconds: 5)))
          throw StateError('Fixture ended');
        return jsonDecode(lines.current) as Map<String, dynamic>;
      }

      final handshake = await readLine();
      final signer = FixtureKey();
      final pub = handshake['publicKey'] as Map<String, dynamic>;
      final verifier = ReceiptVerifier.synthetic({
        handshake['kid'] as String: ReceiptKey(
          x: pub['x'] as String,
          y: pub['y'] as String,
        ),
      });
      final store = MemoryReceiptStore();
      var time = CommercialTime(
        wall: handshake['now'] as int,
        elapsed: 1000,
        boot: 1,
      );
      PremiumAuthority newAuthority() => PremiumAuthority(
        verifier: verifier,
        installationFingerprint: installationFingerprint(signer.jwk),
        store: store,
        time: () => time,
      );
      final authority = newAuthority();
      addTearDown(authority.close);
      await authority.load();
      final http = HttpClient()..findProxy = (_) => 'DIRECT';
      addTearDown(() => http.close(force: true));
      final client = CommercialClient(
        installation: signer,
        transport: (path, body) async {
          final request = await http.postUrl(
            Uri(
              scheme: 'http',
              host: '127.0.0.1',
              port: handshake['listen'] as int,
              path: path,
            ),
          );
          request.headers.contentType = ContentType.json;
          request.write(jsonEncode(body));
          final response = await request.close();
          return (
            status: response.statusCode,
            body:
                jsonDecode(await utf8.decoder.bind(response).join())
                    as Map<String, dynamic>,
          );
        },
      );
      final billing = FixtureBilling();
      addTearDown(billing.updates.close);
      const product = 'lab.lifeos.premium';
      final checkout = CommercialCheckout(
        billing: billing,
        server: client,
        authority: authority,
        product: product,
        basePlans: const {
          CommercialPlan.monthly: 'monthly',
          CommercialPlan.annual: 'annual',
        },
      );
      addTearDown(checkout.dispose);
      await checkout.catalog();
      expect(checkout.price(CommercialPlan.monthly), 'R\$ 19,90');
      expect(checkout.price(CommercialPlan.annual), 'R\$ 179,90');
      expect(checkout.matchesBrlComparison(1990, 17990), true);
      expect(checkout.matchesBrlComparison(2090, 17990), false);
      await checkout.purchase(CommercialPlan.annual);
      expect(billing.selectedPlan, 'annual');
      billing.emit(PlayPurchaseState.canceled, '', product);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(checkout.state, CheckoutState.canceled);
      await checkout.purchase(CommercialPlan.monthly);
      expect(billing.selectedPlan, 'monthly');
      billing.emit(PlayPurchaseState.pending, '', product);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(authority.plan, isNull);
      final active = authority.changes.firstWhere(
        (_) => authority.plan == CommercialPlan.monthly,
      );
      final token = handshake['token'] as String;
      billing.emit(PlayPurchaseState.purchased, token, product);
      await active.timeout(const Duration(seconds: 6));
      expect(authority.plan, CommercialPlan.monthly);
      expect(billing.clientAcknowledgements, 0);
      expect(store.value, isNot(contains(token)));
      final database = AppDatabase.localForTesting(
        identity: LocalDatabaseIdentity(
          'local-v1-68df0349-a36a-4ad7-97b1-b3dbe3f362bf',
        ),
        executor: NativeDatabase.memory(),
        readSyntheticPlan: () => authority.limits,
      );
      addTearDown(database.close);
      await seedLegacyMarketList(database);
      final market = MarketRepository(database);
      final tasks = TasksRepository.local(database);
      final finance = FinanceRepository.local(database);
      final habits = HabitsRepository.local(database);
      final goals = GoalRepository.local(database);
      final study = StudyRepository.local(database);
      final health = HealthRepository.local(database);
      final modules = <(String, int, Future<void> Function(String))>[
        ('task_table', 4, (name) => tasks.addTask(name, 'medium')),
        (
          'transactions',
          11,
          (name) => finance.addTransaction(
            title: name,
            amount: 21.12,
            type: 'expense',
            category: 'Outros',
          ),
        ),
        ('habits', 4, habits.addHabit),
        ('goals', 4, (name) => goals.createGoal(name, 'DIÁRIA', 2)),
        ('subjects', 4, study.createSubject),
        (
          'medications',
          4,
          (name) => health.addMedication(name, DateTime.utc(2026, 12, 8), null),
        ),
      ];
      Future<List<Map<String, Object?>>> rows(String table) async =>
          (await database
                  .customSelect('SELECT * FROM $table ORDER BY rowid')
                  .get())
              .map((row) => row.data)
              .toList();
      final snapshots = <String, List<Map<String, Object?>>>{};
      for (final (table, count, add) in modules) {
        for (var index = 0; index < count; index++) {
          await add('synthetic_private_module_content_45_${table}_$index');
        }
        snapshots[table] = await rows(table);
        expect(snapshots[table], hasLength(count));
      }
      for (var index = 0; index < 31; index++) {
        await market.addItem(
          name: 'synthetic_private_module_content_45_$index',
          quantity: 1,
        );
      }
      final previousRows = await market.watchList().first;
      expect(previousRows, hasLength(31));
      final reopened = newAuthority();
      addTearDown(reopened.close);
      await reopened.load();
      expect(reopened.plan, CommercialPlan.monthly);
      node.stdin.writeln('revoke');
      expect((await readLine())['revoked'], true);
      final move = const Duration(hours: 49).inMilliseconds;
      time = CommercialTime(
        wall: time.wall + move,
        elapsed: time.elapsed + move,
        boot: 1,
      );
      await Future.wait([checkout.resume(), checkout.resume()]);
      expect(authority.plan, isNull);
      final withdrawn = newAuthority();
      addTearDown(withdrawn.close);
      await withdrawn.load();
      expect(withdrawn.plan, isNull);
      for (final (table, _, add) in modules) {
        await expectLater(
          add('Guarded synthetic row'),
          throwsA(isA<PlanQuotaExceeded>()),
          reason: table,
        );
        expect(await rows(table), snapshots[table], reason: table);
      }
      expect(await market.watchList().first, previousRows);
      await expectLater(
        market.addItem(name: 'Guarded synthetic row', quantity: 1),
        throwsA(isA<PlanQuotaExceeded>()),
      );
      node.stdin.writeln('restore');
      expect((await readLine())['restored'], true);
      final hour = const Duration(hours: 1).inMilliseconds;
      time = CommercialTime(
        wall: time.wall + hour,
        elapsed: time.elapsed + hour,
        boot: 1,
      );
      billing.restored = [
        PlayStorePurchase(
          state: PlayPurchaseState.restored,
          productId: product,
          purchaseToken: token,
          obfuscatedAccountId: null,
          pendingCompletePurchase: false,
          isGooglePlay: true,
          nativePurchase: Object(),
        ),
      ];
      await checkout.restore();
      expect(authority.plan, CommercialPlan.monthly);
      for (final (table, count, add) in modules) {
        expect(await rows(table), snapshots[table], reason: table);
        await add('Authorized synthetic row');
        expect(await rows(table), hasLength(count + 1), reason: table);
      }
      expect(await market.watchList().first, previousRows);
      await market.addItem(name: 'Authorized synthetic row', quantity: 1);
      expect(await market.watchList().first, hasLength(32));
      node.stdin.writeln('metrics');
      final metrics = await readLine();
      expect(metrics['acknowledgements'], 1);
      expect(metrics['observed'], 7);
      expect(metrics['forbidden'], false);
    },
    skip: fixture == null,
    timeout: const Timeout(Duration(seconds: 25)),
  );
}
