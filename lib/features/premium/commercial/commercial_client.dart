import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import 'authority.dart';
import 'receipt.dart';

abstract interface class InstallationProof {
  Future<Map<String, String>> publicKey();
  Future<String> sign(String challenge);
}

String installationFingerprint(Map<String, String> publicKey) {
  if (publicKey.length != 4 ||
      publicKey['kty'] != 'EC' ||
      publicKey['crv'] != 'P-256') {
    throw const CommercialUnavailable();
  }
  const spki = [
    0x30,
    0x59,
    0x30,
    0x13,
    0x06,
    0x07,
    0x2a,
    0x86,
    0x48,
    0xce,
    0x3d,
    0x02,
    0x01,
    0x06,
    0x08,
    0x2a,
    0x86,
    0x48,
    0xce,
    0x3d,
    0x03,
    0x01,
    0x07,
    0x03,
    0x42,
    0x00,
    0x04,
  ];
  return sha256.convert([
    ...spki,
    ...decodeCanonical(publicKey['x']!, 32),
    ...decodeCanonical(publicKey['y']!, 32),
  ]).toString();
}

class AndroidInstallationProof implements InstallationProof {
  const AndroidInstallationProof();
  static const _channel = MethodChannel('lifeos.commercial.installation');

  @override
  Future<Map<String, String>> publicKey() async =>
      (await _channel.invokeMapMethod<String, String>('publicKey'))!;

  @override
  Future<String> sign(String challenge) async =>
      (await _channel.invokeMethod<String>('sign', challenge))!;

  Future<({int boot, int elapsed})> time() async {
    final sample = await _channel.invokeMapMethod<String, int>('time');
    final boot = sample?['boot'];
    final elapsed = sample?['elapsed'];
    if (boot == null || boot < 0 || elapsed == null || elapsed < 0) {
      throw const CommercialUnavailable();
    }
    return (boot: boot, elapsed: elapsed);
  }
}

typedef CommercialResponse = ({int status, Map<String, dynamic> body});
typedef CommercialTransport =
    Future<CommercialResponse> Function(String path, Map<String, Object> body);

class CommercialUnavailable implements Exception {
  const CommercialUnavailable();
}

class HttpsCommercialTransport {
  HttpsCommercialTransport(String configuredHost) : _host = configuredHost {
    if (!RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$').hasMatch(_host) ||
        InternetAddress.tryParse(_host) != null) {
      throw ArgumentError('Commercial HTTPS host required');
    }
  }

  final String _host;

  Future<CommercialResponse> send(String path, Map<String, Object> body) async {
    if (!CommercialClient.paths.contains(path))
      throw const CommercialUnavailable();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    Future<CommercialResponse> request() async {
      final outgoing = await client.postUrl(Uri.https(_host, path));
      outgoing.followRedirects = false;
      outgoing.headers.contentType = ContentType.json;
      outgoing.write(jsonEncode(body));
      final incoming = await outgoing.close();
      final bytes = <int>[];
      await for (final chunk in incoming) {
        if (bytes.length + chunk.length > 8192)
          throw const CommercialUnavailable();
        bytes.addAll(chunk);
      }
      return (
        status: incoming.statusCode,
        body: jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
      );
    }

    try {
      return await request().timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const CommercialUnavailable();
    } finally {
      client.close(force: true);
    }
  }
}

enum PurchaseOperation { verify, restore, refresh, replace }

enum PurchaseOutcome {
  authorized,
  pending,
  withdrawn,
  installationLimit,
  rejected,
}

class CommercialResult {
  const CommercialResult(this.outcome, [this.decision]);
  final PurchaseOutcome outcome;
  final CommercialDecision? decision;
}

class CommercialClient {
  CommercialClient({required this._installation, required this._transport});

  static const _register = '/commercial/lab/installations';
  static const _challenge = '/commercial/lab/challenges';
  static const _verify = '/commercial/purchases/verify';
  static const _restore = '/commercial/purchases/restore';
  static const _refresh = '/commercial/entitlement/refresh';
  static const _replace = '/commercial/installations/replace';
  static const paths = {
    _register,
    _challenge,
    _verify,
    _restore,
    _refresh,
    _replace,
  };
  static final _id = RegExp(r'^[A-Za-z0-9_-]{8,96}$');
  static final _token = RegExp(r'^[A-Za-z0-9._~-]{8,1024}$');
  final InstallationProof _installation;
  final CommercialTransport _transport;
  Future<String>? _registration;

  Future<String> _registerInstallation() async {
    final public = await _installation.publicKey();
    if (public.length != 4 ||
        public['kty'] != 'EC' ||
        public['crv'] != 'P-256' ||
        public['x']?.length != 43 ||
        public['y']?.length != 43)
      throw const CommercialUnavailable();
    final result = await _transport(_register, {'publicKey': public});
    final id = result.body['installationId'];
    if (result.status != 201 || id is! String || !_id.hasMatch(id))
      throw const CommercialUnavailable();
    return id;
  }

  Future<String> get installationId {
    return _registration ??= _registerInstallation().catchError((Object _) {
      _registration = null;
      throw const CommercialUnavailable();
    });
  }

  Future<CommercialResult> submit(
    PurchaseOperation operation,
    String identifier, {
    String? replacement,
    String? idempotencyKey,
  }) async {
    final refreshing = operation == PurchaseOperation.refresh;
    final replacing = operation == PurchaseOperation.replace;
    if (!(refreshing ? _id : _token).hasMatch(identifier) ||
        (replacing
            ? replacement == null || !_id.hasMatch(replacement)
            : replacement != null)) {
      throw const CommercialUnavailable();
    }
    final path = switch (operation) {
      PurchaseOperation.verify => _verify,
      PurchaseOperation.restore => _restore,
      PurchaseOperation.refresh => _refresh,
      PurchaseOperation.replace => _replace,
    };
    final installation = await installationId;
    final challenge = await _transport(_challenge, {
      'installationId': installation,
    });
    final nonce = challenge.body['nonce'];
    if (challenge.status != 200 || nonce is! String || !_id.hasMatch(nonce)) {
      throw const CommercialUnavailable();
    }
    final entropy = Random.secure();
    final idempotency =
        idempotencyKey ??
        base64Url
            .encode(List.generate(21, (_) => entropy.nextInt(256)))
            .replaceAll('=', '');
    if (!_id.hasMatch(idempotency)) throw const CommercialUnavailable();
    final hash = sha256
        .convert(
          utf8.encode(
            jsonEncode([path, identifier, if (replacing) replacement]),
          ),
        )
        .toString();
    final proof = await _installation.sign(
      jsonEncode([
        'life-os-commercial-proof-v1',
        'POST',
        path,
        installation,
        nonce,
        idempotency,
        hash,
      ]),
    );
    if (decodeCanonical(proof, 64).length != 64)
      throw const CommercialUnavailable();
    final result = await _transport(path, {
      'installationId': installation,
      'nonce': nonce,
      'idempotencyKey': idempotency,
      'proof': proof,
      if (refreshing)
        'entitlementId': identifier
      else
        'purchaseToken': identifier,
      'replaceInstallationId': ?replacement,
    });
    final returnedReceipt = result.body['authorization'];
    if (result.status == 200 &&
        returnedReceipt is String &&
        returnedReceipt.length <= 4096) {
      final challengeExpiry = challenge.body['expires'];
      // The signed request consumed this challenge, whose lifetime is fixed by v1.
      final authenticatedServerTime =
          refreshing &&
              result.body['status'] == 'unchanged' &&
              result.body['entitlementId'] == identifier &&
              challengeExpiry is int &&
              challengeExpiry > const Duration(minutes: 2).inMilliseconds
          ? challengeExpiry - const Duration(minutes: 2).inMilliseconds
          : null;
      return CommercialResult(
        PurchaseOutcome.authorized,
        ReceiptDecision(
          returnedReceipt,
          authenticatedServerTime: authenticatedServerTime,
        ),
      );
    }
    final revision = result.body['revision'];
    if (refreshing &&
        result.body['entitlementId'] == identifier &&
        revision is int &&
        revision >= 1 &&
        ((result.status == 403 &&
                result.body['error'] == 'INSTALLATION_REVOKED') ||
            (result.status == 409 &&
                result.body['status'] == 'not_entitled'))) {
      return CommercialResult(
        PurchaseOutcome.withdrawn,
        WithdrawnDecision(identifier, revision),
      );
    }
    if (result.status >= 500 || result.status == 429)
      throw const CommercialUnavailable();
    if (result.status == 202)
      return const CommercialResult(PurchaseOutcome.pending);
    if (result.status == 409 &&
        result.body['error'] == 'LAB_INSTALLATION_LIMIT') {
      return const CommercialResult(PurchaseOutcome.installationLimit);
    }
    return const CommercialResult(PurchaseOutcome.rejected);
  }
}
