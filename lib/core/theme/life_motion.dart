import 'package:flutter/material.dart';

const lifeTransitionDuration = Duration(milliseconds: 220);

class LifePageTransitions extends PageTransitionsBuilder {
  const LifePageTransitions();

  @override
  Duration get transitionDuration => lifeTransitionDuration;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => route.isFirst ? child : LifeEntrance(progress: animation, child: child);
}

class LifeEntrance extends StatelessWidget {
  const LifeEntrance({required this.progress, required this.child, super.key});

  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final eased = progress.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: eased.drive(Tween(begin: .72, end: 1.0)),
      child: SlideTransition(
        position: eased.drive(
          Tween(begin: const Offset(0, .018), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}
