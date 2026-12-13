import 'package:flutter/widgets.dart';

/// How long the chart's non-value moments take. The kit holds no tokens: the
/// caller passes its own. Values are never tweened (no growing bars, no
/// sliding points, no counting); only opacity, a marker's scale and a clip.
///
/// [none] (the default) and `MediaQuery.disableAnimationsOf` show the final
/// state at once.
@immutable
final class ChartKitMotion {
  const ChartKitMotion({
    this.arrive = Duration.zero,
    this.quick = Duration.zero,
    this.grow = Duration.zero,
    this.arriving = Curves.linear,
  });

  static const none = ChartKitMotion();

  /// Entrance and data-change fade.
  final Duration arrive;

  /// Selection marker and tooltip fade.
  final Duration quick;

  /// Hairline's left-to-right wipe.
  final Duration grow;
  final Curve arriving;

  bool get isStill =>
      arrive == Duration.zero &&
      quick == Duration.zero &&
      grow == Duration.zero;

  /// [none] when the platform asks for reduced motion.
  ChartKitMotion of(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? none : this;
}
