import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// One polygon of a radar chart: a value per axis, in the axes' order. A
/// value outside the chart's min..max is drawn at the nearest end; a missing
/// or non-finite one at min.
@immutable
final class ChartKitRadarDataSet {
  const ChartKitRadarDataSet({
    required this.values,
    required this.color,
    this.fillOpacity = .2,
    this.strokeWidth,
    this.dash,
    this.label,
    this.semanticsLabel,
  });

  final List<double> values;
  final Color color;

  /// 0 draws the outline only.
  final double fillOpacity;

  /// Null is `ChartKitRadarStyle.strokeWidth`.
  final double? strokeWidth;

  /// Dash then gap, in logical pixels; null or empty draws a solid outline.
  final List<double>? dash;

  /// Caller text for a screen reader: [semanticsLabel], else [label].
  final String? label;
  final String? semanticsLabel;

  @override
  bool operator ==(Object other) =>
      other is ChartKitRadarDataSet &&
      listEquals(other.values, values) &&
      other.color == color &&
      other.fillOpacity == fillOpacity &&
      other.strokeWidth == strokeWidth &&
      listEquals(other.dash, dash) &&
      other.label == label &&
      other.semanticsLabel == semanticsLabel;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(values),
    color,
    fillOpacity,
    strokeWidth,
    dash == null ? null : Object.hashAll(dash!),
    label,
    semanticsLabel,
  );
}

/// What is selected: a data set, and when a finger landed on one of its
/// corners, that [vertex] (an axis index).
@immutable
final class ChartKitRadarSelection {
  const ChartKitRadarSelection(this.dataSet, [this.vertex]);

  final int dataSet;
  final int? vertex;

  @override
  bool operator ==(Object other) =>
      other is ChartKitRadarSelection &&
      other.dataSet == dataSet &&
      other.vertex == vertex;

  @override
  int get hashCode => Object.hash(dataSet, vertex);

  @override
  String toString() => 'ChartKitRadarSelection($dataSet, $vertex)';
}
