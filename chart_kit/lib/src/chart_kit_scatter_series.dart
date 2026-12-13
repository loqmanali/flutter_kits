import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart' show Color;

import 'chart_kit_scatter_shape.dart';

/// One point of a scatter series. [radius] and [color] override the series';
/// [value] (a third dimension) sizes a bubble through
/// [ChartKitScatterSeries.radiusOf] when no [radius] is given.
@immutable
final class ChartKitScatterPoint {
  const ChartKitScatterPoint(
    this.x,
    this.y, {
    this.radius,
    this.color,
    this.value,
  });

  final double x;
  final double y;
  final double? radius;
  final Color? color;
  final double? value;

  @override
  bool operator ==(Object other) =>
      other is ChartKitScatterPoint &&
      other.x == x &&
      other.y == y &&
      other.radius == radius &&
      other.color == color &&
      other.value == value;

  @override
  int get hashCode => Object.hash(x, y, radius, color, value);
}

/// Points sharing a default [color], [radius] and [shape]. The points may be
/// in any order. A bubble chart is a series with [radiusOf]: a point's
/// radius is its own [ChartKitScatterPoint.radius], else [radiusOf] of its
/// value, else [radius].
@immutable
final class ChartKitScatterSeries {
  const ChartKitScatterSeries({
    required this.points,
    required this.color,
    this.radius = 4,
    this.shape = ChartKitScatterShape.circle,
    this.radiusOf,
  });

  final List<ChartKitScatterPoint> points;
  final Color color;
  final double radius;
  final ChartKitScatterShape shape;
  final double Function(double value)? radiusOf;

  double radiusFor(ChartKitScatterPoint p) =>
      p.radius ??
      (p.value != null && radiusOf != null ? radiusOf!(p.value!) : radius);
}
