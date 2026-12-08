import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/services/google_play_billing_client.dart';
import 'authority.dart';
import 'commercial_client.dart';
import 'receipt.dart';

enum CheckoutState {
  idle,
  loading,
  ready,
  pending,
  validating,
  canceled,
  unavailable,
  rejected,
  installationLimit,
  premium,
}

class CommercialCheckout extends ChangeNotifier {
  CommercialCheckout({
    required this._billing,
    required this._server,
    required this.authority,
    required this.product,
    required Map<CommercialPlan, String> basePlans,
  }) : _basePlans = Map.unmodifiable(basePlans) {
    _updates = _billing.purchaseStream.listen(
      (items) =>
          unawaited(_reconcile(items, operation: PurchaseOperation.verify)),
      onError: (Object _) => _set(CheckoutState.unavailable),
    );
    _authorityChanges = authority.changes.listen(
      (_) => _set(
        authority.plan == null
            ? (_state == CheckoutState.premium ? CheckoutState.ready : _state)
            : CheckoutState.premium,
      ),
    );
  }

  final GooglePlayBillingClient _billing;
  final CommercialClient _server;
  final PremiumAuthority authority;
  final String product;
  final Map<CommercialPlan, String> _basePlans;
  final _offers = <CommercialPlan, PlayStoreOffer>{};
  final _inFlight = <String>{};
  late final StreamSubscription<List<PlayStorePurchase>> _updates;
  late final StreamSubscription<void> _authorityChanges;
  CheckoutState _state = CheckoutState.idle;
  bool _closed = false;

  CheckoutState get state => _state;
  String? price(CommercialPlan plan) => _offers[plan]?.formattedPrice;

  bool matchesBrlComparison(int monthlyCents, int annualCents) {
    bool matches(CommercialPlan plan, int cents) {
      final offer = _offers[plan];
      return offer != null &&
          offer.currencyCode == 'BRL' &&
          offer.rawPrice.isFinite &&
          (offer.rawPrice * 100).round() == cents;
    }

    return matches(CommercialPlan.monthly, monthlyCents) &&
        matches(CommercialPlan.annual, annualCents);
  }

  Future<void> catalog() async {
    _set(CheckoutState.loading);
    _offers.clear();
    try {
      if (!await _billing.isAvailable()) throw const CommercialUnavailable();
      final offers = await _billing.queryOffers({product});
      for (final entry in _basePlans.entries) {
        final matches = offers.where(
          (offer) =>
              offer.productId == product &&
              offer.basePlanId == entry.value &&
              offer.offerId == null &&
              offer.offerToken.isNotEmpty &&
              offer.formattedPrice.isNotEmpty,
        );
        if (matches.length == 1) _offers[entry.key] = matches.first;
      }
      _set(_offers.isEmpty ? CheckoutState.unavailable : CheckoutState.ready);
    } catch (_) {
      _set(CheckoutState.unavailable);
    }
  }

  Future<void> purchase(CommercialPlan plan) async {
    if (_state == CheckoutState.pending ||
        _state == CheckoutState.validating ||
        _state == CheckoutState.loading)
      return;
    try {
      _set(CheckoutState.validating);
      final installed = await _server.installationId;
      // Query Play again just before launch. An expired offer is never reused.
      final current = (await _billing.queryOffers({product})).where(
        (offer) =>
            offer.productId == product &&
            offer.basePlanId == _basePlans[plan] &&
            offer.offerId == null &&
            offer.offerToken.isNotEmpty,
      );
      final displayed = _offers[plan];
      if (current.length != 1 ||
          displayed == null ||
          current.first.formattedPrice != displayed.formattedPrice ||
          current.first.currencyCode != displayed.currencyCode) {
        await catalog();
        return;
      }
      _set(CheckoutState.pending);
      if (!await _billing.buy(current.first, installed))
        _set(CheckoutState.unavailable);
    } catch (_) {
      _set(CheckoutState.unavailable);
    }
  }

  Future<void> restore({String? replacement}) async {
    try {
      _set(CheckoutState.validating);
      final ids = await _server.installationId;
      final purchases = await _billing.queryPastPurchases(ids);
      await _reconcile(
        purchases,
        operation: replacement == null
            ? PurchaseOperation.restore
            : PurchaseOperation.replace,
        replacement: replacement,
      );
      if (_state == CheckoutState.validating) _set(CheckoutState.rejected);
    } catch (_) {
      _set(CheckoutState.unavailable);
    }
  }

  Future<void> initialize() async {
    await authority.load();
    await resume();
    if (authority.plan != null || _closed) return;
    try {
      if (!await _billing.isAvailable()) return;
      final purchases = await _billing.queryPastPurchases(
        await _server.installationId,
      );
      await _reconcile(purchases, operation: PurchaseOperation.verify);
    } catch (_) {
      // Startup still admits the local profile if commercial services are unavailable.
    }
  }

  Future<void> resume() => authority.opportunity(
    (entitlement) async =>
        (await _server.submit(PurchaseOperation.refresh, entitlement)).decision,
  );

  Future<void> _reconcile(
    List<PlayStorePurchase> purchases, {
    required PurchaseOperation operation,
    String? replacement,
  }) async {
    for (final purchase in purchases) {
      if (!purchase.isGooglePlay || purchase.productId != product) continue;
      switch (purchase.state) {
        case PlayPurchaseState.pending:
          _set(CheckoutState.pending);
        case PlayPurchaseState.canceled:
          _set(CheckoutState.canceled);
        case PlayPurchaseState.error:
          _set(CheckoutState.unavailable);
        case PlayPurchaseState.purchased || PlayPurchaseState.restored:
          final token = purchase.purchaseToken;
          if (token.isEmpty || !_inFlight.add(token)) continue;
          try {
            _set(CheckoutState.validating);
            final effectiveOperation =
                operation == PurchaseOperation.verify &&
                    purchase.state == PlayPurchaseState.restored
                ? PurchaseOperation.restore
                : operation;
            final result = await _server.submit(
              effectiveOperation,
              token,
              replacement: replacement,
            );
            final decision = result.decision;
            final accepted =
                decision != null && await authority.apply(decision);
            // The server owns acknowledgement. The client never calls completePurchase here.
            _set(switch (result.outcome) {
              PurchaseOutcome.authorized when accepted => CheckoutState.premium,
              PurchaseOutcome.pending => CheckoutState.pending,
              PurchaseOutcome.installationLimit =>
                CheckoutState.installationLimit,
              _ => CheckoutState.rejected,
            });
          } catch (_) {
            _set(CheckoutState.unavailable);
          } finally {
            _inFlight.remove(token);
          }
      }
    }
  }

  void _set(CheckoutState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(_updates.cancel());
    unawaited(_authorityChanges.cancel());
    super.dispose();
  }
}
