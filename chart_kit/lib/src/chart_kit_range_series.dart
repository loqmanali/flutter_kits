import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/painting.dart';

/// One reading as an interval: [low] to [high] at [x].
@immutable
final class ChartKitRangePoint {
  const ChartKitRangePoint(this.x, this.low, this.high);
  final double x;
  final double low;
  final double high;

  @override
  bool operator ==(Object other) =>
      other is ChartKitRangePoint &&
      other.x == x &&
      other.low == low &&
      other.high == high;

  @override
  int get hashCode => Object.hash(x, low, high);
}

/// Intervals drawn as one rounded bar each. The selected one is [color], the
/// others [mutedColor] (default [color] at 55 %). Any low/high pair works;
/// nothing here knows what it measures.
@immutable
final class ChartKitRangeSeries {
  const ChartKitRangeSeries({
    required this.points,
    required this.color,
    this.mutedColor,
  });
  final List<ChartKitRangePoint> points;
  final Color color;
  final Color? mutedColor;

  Color get resting => mutedColor ?? color.withValues(alpha: .55);

  @override
  bool operator ==(Object other) =>
      other is ChartKitRangeSeries &&
      other.color == color &&
      other.mutedColor == mutedColor &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(color, mutedColor, points.length);
}
