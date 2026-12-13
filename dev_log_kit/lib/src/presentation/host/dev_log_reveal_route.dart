import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The log opening from the bubble: a circle grows from [origin] to the whole
/// screen (and shrinks back on pop). With [reduceMotion] it opens at once.
///
/// It is a `MaterialPageRoute`, so the platform's own back gesture (the iOS
/// edge swipe, the Android system back) works as on any other screen: the
/// platform transition runs under a completed animation (it only supplies the
/// gesture, which drives this route's controller and so the circle).
class DevLogRevealRoute extends MaterialPageRoute<void> {
  DevLogRevealRoute({
    required super.builder,
    required this.origin,
    required this.startRadius,
    required this.duration,
    required this.reduceMotion,
  });

  /// Where the circle starts, in the route's own coordinates.
  final Offset origin;
  final double startRadius;
  final Duration duration;
  final bool reduceMotion;

  @override
  Duration get transitionDuration => reduceMotion ? Duration.zero : duration;

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final platform = super.buildTransitions(
      context,
      kAlwaysCompleteAnimation,
      secondaryAnimation,
      child,
    );
    if (reduceMotion) {
      return FadeTransition(opacity: animation, child: platform);
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: curved,
      child: platform,
      builder: (context, child) => ClipPath(
        clipper: _CircleReveal(origin, startRadius, curved.value),
        child: child,
      ),
    );
  }
}

class _CircleReveal extends CustomClipper<Path> {
  const _CircleReveal(this.origin, this.startRadius, this.t);

  final Offset origin;
  final double startRadius;
  final double t;

  @override
  Path getClip(Size size) {
    final farthest = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - origin).distance).reduce(math.max);
    final radius = startRadius + (farthest - startRadius) * t;
    return Path()..addOval(Rect.fromCircle(center: origin, radius: radius));
  }

  @override
  bool shouldReclip(_CircleReveal old) =>
      old.t != t || old.origin != origin || old.startRadius != startRadius;
}
