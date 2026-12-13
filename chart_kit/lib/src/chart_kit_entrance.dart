import 'package:flutter/widgets.dart';

import 'chart_kit_appearance.dart';
import 'chart_kit_fade_in.dart';
import 'chart_kit_motion.dart';

/// How a chart's drawing arrives: hairline wipes in from the start edge over
/// [ChartKitMotion.grow], every other look fades in over
/// [ChartKitMotion.arrive]. Both only reveal the final geometry; nothing
/// moves. Key it by the data to fade a changed chart in.
final class ChartKitEntrance extends StatelessWidget {
  const ChartKitEntrance({
    required this.appearance,
    required this.motion,
    required this.child,
    super.key,
  });

  final ChartKitAppearance appearance;
  final ChartKitMotion motion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wipe = appearance == ChartKitAppearance.hairline;
    return ChartKitFadeIn(
      motion: motion,
      duration: wipe ? motion.grow : motion.arrive,
      builder: (context, t) => t >= 1
          ? child
          : wipe
          ? ClipRect(clipper: _Wipe(t), child: child)
          : Opacity(opacity: t, child: child),
    );
  }
}

final class _Wipe extends CustomClipper<Rect> {
  const _Wipe(this.t);
  final double t;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * t, size.height);

  @override
  bool shouldReclip(_Wipe old) => old.t != t;
}
