import 'package:flutter/widgets.dart';

import 'chart_kit_annotations.dart';
import 'chart_kit_axis_label.dart';
import 'chart_kit_axis_titles.dart';
import 'chart_kit_border.dart';

/// A side of the value axis, logical: `start` is the left under a
/// left-to-right ambient direction and the right under right-to-left.
enum ChartKitAxisSide { start, end }

/// What surrounds the plot: horizontal rules, figures down one side and
/// labels along the bottom. The chart is always drawn left to right, so the
/// value axis is on the left, or on the right when [yLabelsAtEnd].
///
/// The caller builds every label widget, and with it the text, its style and
/// its number formatting; the kit only reserves room and places them.
@immutable
final class ChartKitAxes {
  const ChartKitAxes({
    this.yValues = const [],
    this.yLabel,
    this.yLabelWidth = 0,
    this.yLabelsAtEnd = false,
    this.xLabels = const [],
    this.xLabelsFor,
    this.xLabelHeight = 0,
    this.gridColor,
    this.gridWidth,
    this.gridDash,
    this.xRules = const [],
    this.xRuleDash,
    this.yLabelsAboveLine = false,
    this.yLabelsSide,
    this.yGridInterval,
    this.xGridInterval,
    this.showXGrid,
    this.border,
    this.clipToPlot = false,
    this.annotations,
    this.titles,
  });

  /// Where a horizontal rule is drawn, and a label when [yLabel] is set.
  final List<double> yValues;
  final Widget Function(BuildContext context, double value)? yLabel;

  /// Room reserved beside the plot for the figures.
  final double yLabelWidth;

  /// The figures on the plot's **physical** right edge, whatever the ambient
  /// direction. Use [yLabelsSide] to follow the direction.
  final bool yLabelsAtEnd;

  /// The side of the figures as `start` or `end` of the ambient direction;
  /// when set it wins over [yLabelsAtEnd] (null keeps the physical field).
  final ChartKitAxisSide? yLabelsSide;

  final List<ChartKitAxisLabel> xLabels;

  /// Labels for the visible x range, asked for whenever a zoomed chart's
  /// window changes; when set it replaces [xLabels] while the chart is
  /// zoomed. Without it the [xLabels] inside the window are kept.
  final List<ChartKitAxisLabel> Function(double minX, double maxX)? xLabelsFor;

  /// Room reserved under the plot for [xLabels].
  final double xLabelHeight;

  /// Null falls back to `ColorScheme.outlineVariant` / [ChartKitTheme].
  final Color? gridColor;
  final double? gridWidth;
  final List<double>? gridDash;

  /// X values where a vertical rule is drawn (day dividers), dashed as
  /// [xRuleDash] (dash then gap; null is solid), in the grid's colour.
  final List<double> xRules;
  final List<double>? xRuleDash;

  /// Draws each figure on its rule, bottom-aligned, instead of centred on it.
  final bool yLabelsAboveLine;

  /// Horizontal rules (and figures) at every multiple of this inside the
  /// bounds instead of at [yValues]; null (or not above zero) uses [yValues].
  final double? yGridInterval;

  /// Vertical grid rules at every multiple of this inside the bounds
  /// (default 1 when only [showXGrid] is set); null draws none. Dashed as
  /// the grid. Capped at 512 rules (every nth past that).
  final double? xGridInterval;

  /// Keeps only the vertical grid rules whose x it accepts.
  final bool Function(double x)? showXGrid;

  /// Lines along the plot's edges; null draws none.
  final ChartKitBorder? border;

  /// Clips the series to the plot rectangle; false (the default) leaves them
  /// unclipped.
  final bool clipToPlot;

  /// Reference lines and bands.
  final ChartKitAnnotations? annotations;

  /// Titles that reserve their own room around the plot.
  final ChartKitAxisTitles? titles;
}
