import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/runtime/app_runtime_mode.dart';
import '../commercial/checkout.dart';
import 'package:life_os/core/services/emulator_account_runtime.dart';

import '../domain/entities/premium_status_entity.dart';
import '../domain/services/plan_limits.dart';
import 'premium_provider.dart';

final localCommercialCheckoutProvider = Provider<CommercialCheckout?>(
  (ref) => null,
);

final _localCommercialChanges = StreamProvider<void>(
  (ref) =>
      ref.watch(localCommercialCheckoutProvider)?.authority.changes ??
      const Stream.empty(),
);

final planLimitsProvider = Provider<PlanLimits>((ref) {
  if (ref.watch(appRuntimeModeProvider) == AppRuntimeMode.localFirst) {
    ref.watch(_localCommercialChanges);
    return ref.watch(localCommercialCheckoutProvider)?.authority.limits ??
        PlanLimits.free;
  }
  if (ref.watch(emulatorAccountRuntimeProvider) != null) return PlanLimits.free;
  final premiumStatus = ref.watch(premiumProvider);

  return PlanLimits.fromTier(premiumStatus.tier);
});
