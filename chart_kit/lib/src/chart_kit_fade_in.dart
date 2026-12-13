import 'package:flutter/widgets.dart';

import 'chart_kit_motion.dart';

/// Fades its child in over [duration], from the first frame it is mounted;
/// give it a new key to fade a replacement in. Draws the child as it is,
/// with no animation widget, when [motion] is still.
final class ChartKitFadeIn extends StatelessWidget {
  const ChartKitFadeIn({
    required this.motion,
    required this.duration,
    required this.builder,
    super.key,
  });

  final ChartKitMotion motion;
  final Duration duration;

  /// Builds the child at [progress] 0..1.
  final Widget Function(BuildContext context, double progress) builder;

  @override
  Widget build(BuildContext context) {
    if (motion.isStill || duration == Duration.zero) return builder(context, 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: motion.arriving,
      builder: (context, t, _) => builder(context, t),
    );
  }
}
