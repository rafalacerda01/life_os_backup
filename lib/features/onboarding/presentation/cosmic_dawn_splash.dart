import 'dart:math' as math;

import 'package:flutter/material.dart';

const cosmicDawnBackground = Color(0xFF070B14);

enum CosmicAtmosphere {
  morning(Color(0xFFF5C68D), Color(0xFF9271DE), .67),
  afternoon(Color(0xFFCEDFFF), Color(0xFF697EE8), .55),
  evening(Color(0xFFF4A17F), Color(0xFFC078BA), .64),
  night(Color(0xFFB8BEEE), Color(0xFF7966DF), .36);

  const CosmicAtmosphere(this.horizon, this.glow, this.ambient);

  final Color horizon;
  final Color glow;
  final double ambient;

  static CosmicAtmosphere forLocalTime(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    if (minute < 300 || minute >= 1170) return night;
    if (minute < 720) return morning;
    return minute < 1050 ? afternoon : evening;
  }
}

class CosmicDawnSplash extends StatefulWidget {
  const CosmicDawnSplash({super.key, this.now});

  final DateTime Function()? now;

  @override
  State<CosmicDawnSplash> createState() => _CosmicDawnSplashState();
}

class _CosmicDawnSplashState extends State<CosmicDawnSplash>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _atmosphere = CosmicAtmosphere.forLocalTime(
    (widget.now ?? DateTime.now)().toLocal(),
  );
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6000),
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _reveal = _controller.drive(
    CurveTween(curve: const Interval(0, .14, curve: Curves.easeOutCubic)),
  );
  bool _reduced = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _updateMotion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateMotion();
  }

  void _updateMotion() {
    if (_reduced || !_foreground) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cosmicDawnBackground,
    body: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _SkyPainter(_atmosphere, _reduced ? null : _controller),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - 32),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 6),
                    _brand(context),
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 76,
                            child: _reduced
                                ? const ExcludeSemantics(
                                    child: Divider(
                                      height: 2,
                                      thickness: 2,
                                      color: Color(0xFF9F86CC),
                                    ),
                                  )
                                : const LinearProgressIndicator(
                                    minHeight: 2,
                                    color: Color(0xFFBCA5FD),
                                    backgroundColor: Color(0xFF332750),
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(2),
                                    ),
                                    semanticsLabel:
                                        'Inicialização em andamento',
                                  ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Preparando ambiente seguro',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFEBE2FC)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _brand(BuildContext context) {
    final brand = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 174,
          height: 174,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: _OrbitPainter(
                    _atmosphere,
                    _reduced ? null : _controller,
                  ),
                ),
              ),
              Center(
                child: Image.asset(
                  'assets/branding/life_os_mark.png',
                  width: 80,
                  height: 80,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          const TextSpan(
            text: 'Life',
            children: [
              TextSpan(
                text: ' OS',
                style: TextStyle(color: Color(0xFFBC9AFF)),
              ),
            ],
          ),
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFF6F3FF),
            letterSpacing: -1,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Seu sistema. Sua vida. Seu melhor.',
          style: TextStyle(
            color: Color(0xFFF1E8FF),
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        const Text(
          'Um novo dia.\nNovas possibilidades.',
          style: TextStyle(color: Color(0xFFD8CCEE), height: 1.45),
          textAlign: TextAlign.center,
        ),
      ],
    );
    if (_reduced) return brand;
    return FadeTransition(
      opacity: _reveal.drive(Tween(begin: .2, end: 1.0)),
      child: ScaleTransition(
        scale: _reveal.drive(Tween(begin: .97, end: 1.0)),
        child: brand,
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.atmosphere, this.motion) : super(repaint: motion);

  final CosmicAtmosphere atmosphere;
  final Animation<double>? motion;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final target = Offset(size.width * .51, size.height * .79);
    final extent = math.max(size.width, size.height);
    final t = motion?.value ?? .18;
    final initialGlow = math.min(1.0, .65 + t * 4);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(cosmicDawnBackground, atmosphere.glow, .32)!,
          cosmicDawnBackground,
          const Color(0xFF050810),
        ],
        stops: const [0, .64, 1],
      ).createShader(Rect.fromCircle(center: target, radius: extent * .79));
    canvas.drawRect(Offset.zero & size, paint);

    paint.shader = null;
    for (var index = 0; index < 38; index++) {
      final x = ((index * 89 + 23) % 211) / 211 * size.width;
      final y = ((index * 131 + 47) % 227) / 227 * size.height * .73;
      final twinkle = math.sin(t * 12 + index) * .095;
      paint.color = const Color(0xFFE1D9FF).withValues(
        alpha: (.19 + atmosphere.ambient * .26 + twinkle).clamp(0, 1),
      );
      canvas.drawCircle(Offset(x, y), index % 11 == 0 ? 1.25 : .65, paint);
    }
    if (motion != null && t > .23 && t < .56) {
      final progress = (t - .23) / .33;
      final head = Offset(
        size.width * (.97 - progress * .21),
        size.height * (.16 + progress * .11),
      );
      final tail = head + const Offset(27, -14);
      paint
        ..strokeWidth = .8
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(
              0xFFDDD0FF,
            ).withValues(alpha: .32 * math.sin(progress * math.pi)),
          ],
        ).createShader(Rect.fromPoints(tail, head));
      canvas.drawLine(tail, head, paint);
    }

    final radius = math.max(size.width * .84, size.height * .55);
    final planet = Offset(target.dx, target.dy + radius);
    final planetRect = Rect.fromCircle(center: planet, radius: radius);
    paint.shader =
        RadialGradient(
          colors: [
            atmosphere.horizon.withValues(
              alpha: atmosphere.ambient * initialGlow,
            ),
            atmosphere.glow.withValues(alpha: .14),
            Colors.transparent,
          ],
          stops: const [0, .48, 1],
        ).createShader(
          Rect.fromCenter(
            center: target,
            width: radius * 1.14,
            height: radius * .45,
          ),
        );
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(const Color(0xFF16192F), atmosphere.glow, .40)!,
        const Color(0xFF0B1020),
        const Color(0xFF04060D),
      ],
      stops: const [0, .16, .39],
    ).createShader(planetRect);
    canvas.drawCircle(planet, radius, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader =
          LinearGradient(
            colors: [
              Colors.transparent,
              atmosphere.glow.withValues(alpha: .6),
              atmosphere.horizon.withValues(alpha: .88 * initialGlow),
              atmosphere.glow.withValues(alpha: .48),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCenter(center: target, width: size.width, height: 10),
          );
    canvas.drawCircle(planet, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.atmosphere != atmosphere || oldDelegate.motion != motion;
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.atmosphere, this.motion) : super(repaint: motion);

  final CosmicAtmosphere atmosphere;
  final Animation<double>? motion;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final halo = Rect.fromCircle(center: center, radius: size.shortestSide / 2);
    final t = motion?.value ?? .35;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          atmosphere.glow.withValues(alpha: .05),
          atmosphere.glow.withValues(alpha: .24),
          Colors.transparent,
        ],
        stops: const [.22, .53, 1],
      ).createShader(halo);
    canvas.drawCircle(center, halo.width / 2, paint);
    for (var index = 0; index < 2; index++) {
      final orbit = Rect.fromCenter(
        center: Offset.zero,
        width: index == 0 ? 147 : 158,
        height: index == 0 ? 99 : 118,
      );
      final phase = (index == 0 ? t * 1.55 : -t * 1.07) * math.pi * 2;
      final base = atmosphere.glow;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate((index == 0 ? -.43 : .35) + math.sin(phase) * .07);
      paint
        ..strokeWidth = index == 0 ? 1.6 : 1
        ..style = PaintingStyle.stroke
        ..shader = SweepGradient(
          transform: GradientRotation(phase),
          colors: [
            base.withValues(alpha: .12),
            base.withValues(alpha: .76),
            const Color(0xFFECE0FF),
            base.withValues(alpha: .12),
          ],
          stops: const [0, .35, .59, 1],
        ).createShader(orbit);
      canvas.drawOval(orbit, paint);
      paint
        ..shader = null
        ..style = PaintingStyle.fill
        ..color = const Color(0xFFE9DBFF);
      canvas.drawCircle(
        Offset(
          math.cos(phase) * orbit.width / 2,
          math.sin(phase) * orbit.height / 2,
        ),
        index == 0 ? 2.1 : 1.55,
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      oldDelegate.atmosphere != atmosphere || oldDelegate.motion != motion;
}
