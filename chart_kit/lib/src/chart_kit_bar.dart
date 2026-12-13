import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// One bar: its [value], its fill, and an optional [outlineColor] ring
/// (a selection). A [gradient] paints the bar instead of [color], laid over
/// the bar's own rectangle.
@immutable
final class ChartKitBar {
  const ChartKitBar({
    required this.value,
    required this.color,
    this.outlineColor,
    this.gradient,
  });
  final double value;
  final Color color;
  final Color? outlineColor;
  final Gradient? gradient;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBar &&
      other.value == value &&
      other.color == color &&
      other.outlineColor == outlineColor &&
      other.gradient == gradient;

  @override
  int get hashCode => Object.hash(value, color, outlineColor, gradient);
}
