import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

enum CommercialPlan { monthly, annual }

const receiptLifetime = Duration(days: 30);
const refreshInterval = Duration(hours: 48);
const commercialPackage = 'com.rafalacerda.lifeos';

class ReceiptKey {
  ReceiptKey({required String x, required String y}) {
    final curve = ECCurve_prime256v1();
    final bytes = Uint8List.fromList([
      4,
      ...decodeCanonical(x, 32),
      ...decodeCanonical(y, 32),
    ]);
    final point = curve.curve.decodePoint(bytes);
    if (point == null || point.isInfinity)
      throw const FormatException('Invalid P-256 key');
    publicKey = ECPublicKey(point, curve);
  }

  late final ECPublicKey publicKey;
}

Uint8List decodeCanonical(String input, [int? expectedLength]) {
  if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(input)) {
    throw const FormatException('Invalid base64url');
  }
  final bytes = base64Url.decode(base64Url.normalize(input));
  if (base64Url.encode(bytes).replaceAll('=', '') != input ||
      (expectedLength != null && bytes.length != expectedLength)) {
    throw const FormatException('Invalid base64url');
  }
  return bytes;
}

BigInt _unsigned(Iterable<int> bytes) =>
    bytes.fold(BigInt.zero, (value, byte) => (value << 8) | BigInt.from(byte));

bool _exact(Map<String, dynamic> value, Set<String> names) =>
    value.length == names.length && names.every(value.containsKey);

bool _atom(Object? value) =>
    value is String && RegExp(r'^[A-Za-z0-9_-]{8,96}$').hasMatch(value);

class CommercialReceipt {
  const CommercialReceipt._({
    required this.token,
    required this.entitlementId,
    required this.plan,
    required this.revision,
    required this.issuedAt,
    required this.expiresAt,
  });

  final String token;
  final String entitlementId;
  final CommercialPlan plan;
  final int revision;
  final int issuedAt;
  final int expiresAt;
}

class ReceiptVerifier {
  ReceiptVerifier({
    required this.issuer,
    required this.audience,
    required this.type,
    required this.product,
    required Map<String, ReceiptKey> keys,
  }) : _keys = Map.unmodifiable(keys);

  factory ReceiptVerifier.synthetic(Map<String, ReceiptKey> keys) =>
      ReceiptVerifier(
        issuer: 'life-os-commercial-synthetic-lab',
        audience: 'life-os-android-commercial-lab',
        type: 'lifeos-lab+jwt',
        product: 'lab.lifeos.premium',
        keys: keys,
      );

  final String issuer;
  final String audience;
  final String type;
  final String product;
  final Map<String, ReceiptKey> _keys;

  CommercialReceipt? verify(String token, String installation) {
    try {
      if (token.length > 4096 ||
          !RegExp(r'^[a-f0-9]{64}$').hasMatch(installation))
        return null;
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final header = _json(parts[0]);
      if (!_exact(header, {'alg', 'typ', 'kid'}) ||
          header['alg'] != 'ES256' ||
          header['typ'] != type ||
          !_atom(header['kid']))
        return null;
      final key = _keys[header['kid']];
      if (key == null) return null;
      final bytes = decodeCanonical(parts[2], 64);
      final signer = ECDSASigner(SHA256Digest())
        ..init(false, PublicKeyParameter<ECPublicKey>(key.publicKey));
      if (!signer.verifySignature(
        Uint8List.fromList(utf8.encode('${parts[0]}.${parts[1]}')),
        ECSignature(_unsigned(bytes.take(32)), _unsigned(bytes.skip(32))),
      ))
        return null;
      final receipt = _json(parts[1]);
      if (!_exact(receipt, {
            'iss',
            'aud',
            'version',
            'entitlementId',
            'packageName',
            'product',
            'plan',
            'installation',
            'state',
            'revision',
            'jti',
            'issuedAt',
            'commercialEntitlementExpiresAt',
            'offlineExpiresAt',
          }) ||
          receipt['iss'] != issuer ||
          receipt['aud'] != audience ||
          receipt['version'] != 1 ||
          receipt['packageName'] != commercialPackage ||
          receipt['product'] != product ||
          receipt['installation'] != installation ||
          !_atom(receipt['entitlementId']) ||
          !_atom(receipt['jti']) ||
          !const {'ACTIVE', 'CANCELED', 'GRACE'}.contains(receipt['state']))
        return null;
      final plan = switch (receipt['plan']) {
        'monthly' => CommercialPlan.monthly,
        'annual' => CommercialPlan.annual,
        _ => null,
      };
      final revision = receipt['revision'];
      final issued = receipt['issuedAt'];
      final expires = receipt['offlineExpiresAt'];
      final commercialExpiry = receipt['commercialEntitlementExpiresAt'];
      if (plan == null ||
          revision is! int ||
          revision < 1 ||
          issued is! int ||
          issued <= 0 ||
          expires is! int ||
          commercialExpiry is! int ||
          expires <= issued ||
          expires > 8640000000000000)
        return null;
      final policyExpiry = issued + receiptLifetime.inMilliseconds;
      if (expires !=
          (commercialExpiry < policyExpiry ? commercialExpiry : policyExpiry)) {
        return null;
      }
      return CommercialReceipt._(
        token: token,
        entitlementId: receipt['entitlementId'] as String,
        plan: plan,
        revision: revision,
        issuedAt: issued,
        expiresAt: expires,
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on TypeError {
      return null;
    }
  }

  static Map<String, dynamic> _json(String segment) =>
      jsonDecode(utf8.decode(decodeCanonical(segment))) as Map<String, dynamic>;
}
