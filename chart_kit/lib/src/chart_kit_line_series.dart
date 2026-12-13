import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/painting.dart';

import 'chart_kit_line_shape.dart';
import 'chart_kit_look.dart';
import 'chart_kit_point.dart';

/// Points drawn as one polyline. A null [color] / [strokeWidth] falls back to
/// the ambient `ColorScheme.primary` / `ChartKitTheme.strokeWidth`; a
/// [strokeWidth] of 0 draws no line (dots alone).
///
/// A [dotRadius] above 0 marks every point with a dot of [dotColor] (default
/// the line's colour), ringed by [dotStrokeWidth] of [dotStrokeColor] outside
/// the radius. A [fill] shades the ground under the line, its gradient laid
/// over the whole plot.
///
/// [shape] joins the points (default straight; see [ChartKitLineShape]). A
/// [gradient] paints the stroke instead of [color], laid over the whole
/// plot; [aboveFill] shades the ground between the line and the top of the
/// plot. A point with no value (`ChartKitPoint.gap`, NaN, infinity) breaks
/// the series: no line or fill across it, no dot on it.
///
/// [dash] (dash then gap) and [hollow] default, for a series after the
/// first, to what the chart's appearance says; a number the appearance sets
/// (line width, dot size) overrides the series' own. Colours always stay the
/// caller's.
@immutable
final class ChartKitLineSeries {
  const ChartKitLineSeries({
    required this.points,
    this.color,
    this.strokeWidth,
    this.dotRadius = 0,
    this.dotColor,
    this.dotStrokeWidth = 0,
    this.dotStrokeColor,
    this.fill,
    this.dash,
    this.hollow,
    this.hollowBorder = 2,
    this.shape = ChartKitLineShape.straight,
    this.gradient,
    this.aboveFill,
  });
  final List<ChartKitPoint> points;
  final Color? color;
  final double? strokeWidth;
  final double dotRadius;
  final Color? dotColor;
  final double dotStrokeWidth;
  final Color? dotStrokeColor;
  final Gradient? fill;
  final List<double>? dash;
  final bool? hollow;
  final double hollowBorder;
  final ChartKitLineShape shape;
  final Gradient? gradient;
  final Gradient? aboveFill;

  /// This series as series number [index] is drawn under [look]. [surface]
  /// is the ring and hollow-fill colour. A [dense] view takes the look's
  /// smaller dots and shorter dash.
  ChartKitLineSeries resolved({
    required Color color,
    required double strokeWidth,
    ChartKitLook look = const ChartKitLook(),
    int index = 0,
    Color? surface,
    bool dense = false,
  }) {
    final first = index == 0;
    final lookWidth = first
        ? look.lineWidth
        : look.secondaryLineWidth ?? look.lineWidth;
    final width = this.strokeWidth == 0
        ? 0.0
        : lookWidth ?? this.strokeWidth ?? strokeWidth;
    final looksDots = look.dotDiameter != null && dotRadius > 0;
    final diameter = (dense ? look.denseDotDiameter : null) ?? look.dotDiameter;
    final secondaryDash =
        (dense ? look.denseSecondaryDash : null) ?? look.secondaryDash;
    return ChartKitLineSeries(
      points: points,
      color: this.color ?? color,
      strokeWidth: width,
      dotRadius: looksDots ? diameter! / 2 : dotRadius,
      dotColor: dotColor ?? this.color ?? color,
      dotStrokeWidth: looksDots ? look.dotHalo : dotStrokeWidth,
      dotStrokeColor: dotStrokeColor ?? surface,
      fill: fill,
      dash: dash ?? (first ? const [] : secondaryDash),
      hollow: hollow ?? (!first && look.hollowSecondary),
      hollowBorder: look.hollowBorder,
      shape: shape,
      gradient: gradient,
      aboveFill: aboveFill,
    );
  }

  /// How far the drawing reaches past its points, for the plot's inset.
  double get reach => [
    (strokeWidth ?? 0) / 2,
    if (dotRadius > 0) dotRadius + dotStrokeWidth,
  ].reduce((a, b) => a > b ? a : b);

  @override
  bool operator ==(Object other) =>
      other is ChartKitLineSeries &&
      other.color == color &&
      other.strokeWidth == strokeWidth &&
      other.dotRadius == dotRadius &&
      other.dotColor == dotColor &&
      other.dotStrokeWidth == dotStrokeWidth &&
      other.dotStrokeColor == dotStrokeColor &&
      other.fill == fill &&
      other.hollow == hollow &&
      other.hollowBorder == hollowBorder &&
      other.shape == shape &&
      other.gradient == gradient &&
      other.aboveFill == aboveFill &&
      listEquals(other.dash, dash) &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(
    color,
    strokeWidth,
    dotRadius,
    dotColor,
    dotStrokeWidth,
    dotStrokeColor,
    fill,
    points.length,
    hollow,
    shape,
    gradient,
    aboveFill,
  );
}
