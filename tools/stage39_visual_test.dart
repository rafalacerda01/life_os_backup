import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/premium/domain/services/plan_limits.dart';

import '../test/features/home/presentation/screens/orbital_assembly_test.dart'
    as home;
import '../test/features/health/presentation/private_cycle_card_test.dart'
    as cycle;
import 'stage39_evidence_support.dart';

void main() {
  installEvidence();

  testWidgets('real local-first Home frames with Stage 39 motion', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    home.lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(home.orbitalFixture());
    await home.reveal(tester);
    await shot(tester, 'orbital-0000');
    for (final ms in [250, 500, 750, 1050]) {
      await tester.pump(Duration(milliseconds: ms == 1050 ? 300 : 250));
      await shot(tester, 'orbital-$ms');
    }
  });

  testWidgets('reduced motion presents immediately', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    home.lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(home.orbitalFixture(reduce: true));
    await home.reveal(tester);
    await shot(tester, 'orbital-reduced');
  });

  testWidgets('private entry in the real Health screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(cycle.healthScreenFixture(PlanLimits.free));
    await tester.pumpAndSettle();
    await cycle.showCycleCard(tester);
    await shot(tester, 'health-private-cycle');
  });

  testWidgets('original Cosmic Dawn', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    home.lifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpWidget(home.orbitalFixture());
    await tester.pump(const Duration(milliseconds: 3100));
    await shot(tester, 'cosmic-dawn-original');
  });

  for (final width in [320, 360, 390, 412]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('cycle card $width / $scale', (tester) async {
        await tester.binding.setSurfaceSize(Size(width.toDouble(), 650));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(cycle.cycleCardFixture(scale: scale));
        await tester.pumpAndSettle();
        await shot(tester, 'private-cycle-$width-$scale');
      });
    }
  }
}
