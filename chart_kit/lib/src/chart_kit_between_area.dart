import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// The ground between two series of a line chart, by index into its
/// `series`, drawn behind the lines. A [gradient] wins over [color]. Where
/// either series has a gap the area breaks too, and it exists only where
/// both have values.
@immutable
final class ChartKitBetweenArea {
  const ChartKitBetweenArea({
    required this.fromSeries,
    required this.toSeries,
    this.color,
    this.gradient,
  });
  final int fromSeries;
  final int toSeries;
  final Color? color;
  final Gradient? gradient;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBetweenArea &&
      other.fromSeries == fromSeries &&
      other.toSeries == toSeries &&
      other.color == color &&
      other.gradient == gradient;

  @override
  int get hashCode => Object.hash(fromSeries, toSeries, color, gradient);
}
