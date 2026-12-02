import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Moves the existing Home sections into place without rebuilding their content.
class OrbitalAssembly extends StatelessWidget {
  const OrbitalAssembly({
    required this.progress,
    required this.start,
    required this.end,
    required this.child,
    super.key,
  });

  static const duration = Duration(milliseconds: 2500);

  final Animation<double>? progress;
  final double start;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress ?? kAlwaysCompleteAnimation,
    child: child,
    builder: (context, child) {
      final position = Interval(
        start,
        end,
        curve: Curves.easeOutCubic,
      ).transform(progress?.value ?? 1);
      final remaining = 1 - position;
      return Opacity(
        opacity: 1 - 0.28 * remaining,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, 8 * remaining),
          child: Transform.scale(scale: 1 - 0.012 * remaining, child: child),
        ),
      );
    },
  );
}

/// A brief violet reflection follows the outside edge of the real score ring.
class OrbitalScoreHighlight extends CustomPainter {
  OrbitalScoreHighlight(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = const Interval(0.18, 1).transform(progress.value);
    if (phase <= 0 || phase >= 1) return;

    final strength = math.sin(math.pi * phase);
    final ring = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 + 1.5,
    );
    final glow = Paint()
      ..color = const Color(0xFFC4A7FF).withValues(alpha: 0.66 * strength)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(ring, -1.5 + phase * 2.2, 0.54, false, glow);
  }

  @override
  bool shouldRepaint(OrbitalScoreHighlight oldDelegate) =>
      oldDelegate.progress != progress;
}
