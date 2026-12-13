import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// One piece of a stacked bar: [value] long (negative grows down), in
/// [color] or [gradient].
@immutable
final class ChartKitBarSegment {
  const ChartKitBarSegment(this.value, this.color, {this.gradient});
  final double value;
  final Color color;
  final Gradient? gradient;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBarSegment &&
      other.value == value &&
      other.color == color &&
      other.gradient == gradient;

  @override
  int get hashCode => Object.hash(value, color, gradient);
}

/// Segments piled on one rod at [x]: positive values stack up from the
/// baseline, negative ones down from it, each in the order given.
@immutable
final class ChartKitBarStack {
  const ChartKitBarStack(this.x, this.segments);
  final double x;
  final List<ChartKitBarSegment> segments;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBarStack &&
      other.x == x &&
      other.segments.length == segments.length &&
      [
        for (var i = 0; i < segments.length; i++)
          other.segments[i] == segments[i],
      ].every((same) => same);

  @override
  int get hashCode => Object.hash(x, segments.length);
}
