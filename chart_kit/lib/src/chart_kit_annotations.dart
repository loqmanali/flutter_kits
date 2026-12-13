import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

/// Where a reference line's label stands, always inside the plot. For a
/// horizontal line `start` is its left end and `end` its right end, both
/// just above the line; `above` and `below` centre the label on the line's
/// span. For a vertical line `start` is its top end and `end` its bottom
/// end, both to the right of the line; `above` and `below` centre the label
/// on the line at the top or at the bottom of the plot. The label is moved
/// the least that keeps it whole inside the plot.
enum ChartKitLabelPlacement { start, end, above, below }

/// A rule across the plot at one value. Drawn with the grid, under the
/// series; a value outside the chart's bounds is not drawn.
@immutable
final class ChartKitReferenceLine {
  /// A horizontal line at y = [value].
  const ChartKitReferenceLine.y(
    this.value, {
    required this.color,
    this.width = 1,
    this.dash,
    this.label,
    this.text,
    this.textStyle,
    this.placement = ChartKitLabelPlacement.end,
  }) : axis = Axis.horizontal;

  /// A vertical line at x = [value].
  const ChartKitReferenceLine.x(
    this.value, {
    required this.color,
    this.width = 1,
    this.dash,
    this.label,
    this.text,
    this.textStyle,
    this.placement = ChartKitLabelPlacement.start,
  }) : axis = Axis.vertical;

  final double value;

  /// The direction the line runs: horizontal for `.y`, vertical for `.x`.
  final Axis axis;
  final Color color;
  final double width;

  /// Dash then gap; null is solid.
  final List<double>? dash;

  /// A caller-built label, or [text] set in [textStyle] (merged over the
  /// ambient text style).
  final Widget? label;
  final String? text;
  final TextStyle? textStyle;
  final ChartKitLabelPlacement placement;

  bool get hasLabel => label != null || text != null;

  bool _paintsLike(ChartKitReferenceLine o) =>
      o.value == value &&
      o.axis == axis &&
      o.color == color &&
      o.width == width &&
      listEquals(o.dash, dash);
}

/// A filled span across the plot, between two y values (`.y`) or two x
/// values (`.x`). Drawn first, under the grid. A span partly outside the
/// bounds is clamped to them; one wholly outside is not drawn.
@immutable
final class ChartKitBand {
  const ChartKitBand.y(this.from, this.to, {required this.color})
    : axis = Axis.horizontal;
  const ChartKitBand.x(this.from, this.to, {required this.color})
    : axis = Axis.vertical;

  final double from;
  final double to;

  /// Horizontal for a band between two y values, vertical between two x.
  final Axis axis;
  final Color color;

  bool _paintsLike(ChartKitBand o) =>
      o.from == from && o.to == to && o.axis == axis && o.color == color;
}

/// Reference lines and bands for a chart's [ChartKitAxes.annotations].
@immutable
final class ChartKitAnnotations {
  const ChartKitAnnotations({this.lines = const [], this.bands = const []});

  final List<ChartKitReferenceLine> lines;
  final List<ChartKitBand> bands;

  bool get isEmpty => lines.isEmpty && bands.isEmpty;

  /// Whether [other] draws the same lines and bands (labels aside).
  bool paintsLike(ChartKitAnnotations other) {
    if (identical(this, other)) return true;
    if (lines.length != other.lines.length ||
        bands.length != other.bands.length) {
      return false;
    }
    for (var i = 0; i < lines.length; i++) {
      if (!lines[i]._paintsLike(other.lines[i])) return false;
    }
    for (var i = 0; i < bands.length; i++) {
      if (!bands[i]._paintsLike(other.bands[i])) return false;
    }
    return true;
  }
}
