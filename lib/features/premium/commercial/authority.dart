import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/services/plan_limits.dart';
import 'receipt.dart';

class CommercialTime {
  const CommercialTime({
    required this.wall,
    required this.elapsed,
    required this.boot,
  });
  final int wall;
  final int elapsed;
  final int boot;
}

abstract interface class CommercialReceiptStore {
  Future<String?> read();
  Future<void> write(String value);
}

class EncryptedCommercialReceiptStore implements CommercialReceiptStore {
  const EncryptedCommercialReceiptStore(this._storage);
  final FlutterSecureStorage _storage;
  static const _key = 'lifeos.commercial.receipt.v1';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);
}

sealed class CommercialDecision {
  const CommercialDecision();
}

class ReceiptDecision extends CommercialDecision {
  const ReceiptDecision(this.token, {this.authenticatedServerTime});
  final String token;
  final int? authenticatedServerTime;
}

class WithdrawnDecision extends CommercialDecision {
  const WithdrawnDecision(this.entitlementId, this.revision);
  final String entitlementId;
  final int revision;
}

class PremiumAuthority {
  PremiumAuthority({
    required this._verifier,
    required String installationFingerprint,
    required this._store,
    required this._time,
  }) : _installation = installationFingerprint;

  static const _skewMs = 2 * 60 * 1000;
  final ReceiptVerifier _verifier;
  final String _installation;
  final CommercialReceiptStore _store;
  final CommercialTime Function() _time;
  final _changes = StreamController<void>.broadcast();
  Future<void> _writes = Future<void>.value();
  Future<void>? _refresh;
  CommercialReceipt? _receipt;
  CommercialTime? _anchor;
  String? _entitlement;
  int _revision = 0;
  int _issued = 0;
  bool _withdrawn = false;
  bool _clockSuspect = false;
  bool _storageHealthy = false;
  int? _attemptElapsed;
  Timer? _expiry;

  Stream<void> get changes => _changes.stream;
  CommercialPlan? get plan {
    final receipt = _receipt;
    final now = _effectiveNow();
    return _storageHealthy &&
            !_withdrawn &&
            receipt != null &&
            now != null &&
            now >= receipt.issuedAt &&
            now < receipt.expiresAt
        ? receipt.plan
        : null;
  }

  PlanLimits get limits => plan == null ? PlanLimits.free : PlanLimits.premium;

  bool get needsValidationAfterReboot {
    final anchor = _anchor;
    final receipt = _receipt;
    if (!_storageHealthy || _withdrawn || anchor == null || receipt == null) {
      return false;
    }
    final now = _time();
    return now.boot >= 0 && now.boot != anchor.boot;
  }

  Future<void> load() => _serialize(() async {
    try {
      final raw = await _store.read();
      if (raw == null) {
        _storageHealthy = true;
        return;
      }
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final entitlement = data['entitlement'] as String;
      final revision = data['revision'] as int;
      final issued = data['issued'] as int;
      final withdrawn = data['withdrawn'] as bool;
      final token = data['token'] as String?;
      final anchor = CommercialTime(
        wall: data['wall'] as int,
        elapsed: data['elapsed'] as int,
        boot: data['boot'] as int,
      );
      final receipt = token == null
          ? null
          : _verifier.verify(token, _installation);
      if (entitlement.isEmpty ||
          revision < 1 ||
          issued <= 0 ||
          anchor.wall <= 0 ||
          anchor.elapsed < 0 ||
          anchor.boot < 0 ||
          (withdrawn
              ? token != null
              : receipt == null ||
                    receipt.entitlementId != entitlement ||
                    receipt.revision != revision ||
                    receipt.issuedAt != issued))
        throw const FormatException('Invalid stored authorization');
      _entitlement = entitlement;
      _revision = revision;
      _issued = issued;
      _withdrawn = withdrawn;
      _receipt = receipt;
      _anchor = anchor;
      _storageHealthy = true;
    } catch (_) {
      _receipt = null;
      _storageHealthy = false;
    } finally {
      _notify();
    }
  });

  int? _effectiveNow() {
    final anchor = _anchor;
    if (anchor == null || _clockSuspect) return null;
    final now = _time();
    final delta = now.elapsed - anchor.elapsed;
    if (now.boot != anchor.boot ||
        delta < 0 ||
        now.wall < anchor.wall + delta - _skewMs) {
      _clockSuspect = true;
      return null;
    }
    return max(now.wall, anchor.wall + delta);
  }

  Future<bool> apply(CommercialDecision decision) async {
    var changed = false;
    await _serialize(() async {
      if (decision is WithdrawnDecision) {
        if (decision.entitlementId != _entitlement ||
            decision.revision < _revision)
          return;
        _receipt = null;
        _revision = decision.revision;
        _withdrawn = true;
        _notify();
        await _persist();
        changed = _storageHealthy;
        return;
      }
      final authorization = decision as ReceiptDecision;
      final receipt = _verifier.verify(authorization.token, _installation);
      final now = _time();
      if (receipt == null ||
          now.boot < 0 ||
          now.elapsed < 0 ||
          receipt.issuedAt > now.wall + _skewMs ||
          now.wall >= receipt.expiresAt)
        return;
      final newEntitlement =
          _entitlement != null && receipt.entitlementId != _entitlement;
      if (newEntitlement) {
        if (plan != null || receipt.issuedAt <= _issued) return;
      } else if (receipt.issuedAt < _issued ||
          receipt.revision < _revision ||
          (_withdrawn && receipt.revision <= _revision)) {
        return;
      }
      var anchorWall = max(now.wall, receipt.issuedAt);
      if (receipt.issuedAt == _issued && receipt.revision == _revision) {
        if (_receipt?.token != receipt.token) return;
        if (_effectiveNow() != null) {
          changed = plan != null;
          return;
        }
        final confirmed = authorization.authenticatedServerTime;
        final previous = _anchor;
        if (confirmed == null ||
            previous == null ||
            confirmed < receipt.issuedAt ||
            confirmed < previous.wall - _skewMs ||
            (confirmed - now.wall).abs() > _skewMs) {
          return;
        }
        // Re-anchor the exact stored receipt without changing its issue or expiry.
        anchorWall = max(previous.wall, max(anchorWall, confirmed));
        if (anchorWall >= receipt.expiresAt) return;
      }
      _entitlement = receipt.entitlementId;
      _revision = receipt.revision;
      _issued = receipt.issuedAt;
      _withdrawn = false;
      _receipt = receipt;
      _anchor = CommercialTime(
        wall: anchorWall,
        elapsed: now.elapsed,
        boot: now.boot,
      );
      _clockSuspect = false;
      await _persist();
      changed = plan != null;
      _notify();
    });
    return changed;
  }

  Future<void> _persist() async {
    final anchor = _anchor!;
    try {
      await _store.write(
        jsonEncode({
          'entitlement': _entitlement,
          'revision': _revision,
          'issued': _issued,
          'withdrawn': _withdrawn,
          'token': _receipt?.token,
          'wall': anchor.wall,
          'elapsed': anchor.elapsed,
          'boot': anchor.boot,
        }),
      );
      _storageHealthy = true;
    } catch (_) {
      _storageHealthy = false;
      _receipt = null;
    }
  }

  Future<void> _serialize(Future<void> Function() action) {
    final operation = _writes.then((_) => action());
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<void> opportunity(
    Future<CommercialDecision?> Function(String) confirm,
  ) {
    final running = _refresh;
    if (running != null) return running;
    final entitlement = _entitlement;
    if (entitlement == null) return Future<void>.value();
    final sample = _time();
    final trustedNow = _effectiveNow();
    _notify();
    if (trustedNow != null &&
        trustedNow < _issued + refreshInterval.inMilliseconds) {
      return Future<void>.value();
    }
    final previousAttempt = _attemptElapsed;
    if (previousAttempt != null &&
        sample.elapsed >= previousAttempt &&
        sample.elapsed - previousAttempt <
            const Duration(minutes: 5).inMilliseconds) {
      return Future<void>.value();
    }
    _attemptElapsed = sample.elapsed;
    return _refresh = Future<void>(() async {
      try {
        final decision = await confirm(entitlement);
        if (decision != null) await apply(decision);
      } catch (_) {
        // The existing expiration is authoritative during a network failure.
      } finally {
        _refresh = null;
      }
    });
  }

  void _notify() {
    if (_changes.isClosed) return;
    _expiry?.cancel();
    final now = _effectiveNow();
    final limit = _receipt?.expiresAt;
    if (now != null && limit != null && limit > now) {
      _expiry = Timer(Duration(milliseconds: limit - now), _notify);
    }
    _changes.add(null);
  }

  Future<void> close() {
    _expiry?.cancel();
    return _changes.close();
  }
}
