import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'chart_kit_axes.dart';
import 'chart_kit_point.dart';

/// Where everything stands in a chart box of [size]: the [plot] left after
/// the axes took their room, and the [data] area inside it, pulled in by
/// [inset] so a stroke or a dot on an edge is not cut in half.
///
/// [windowed] says the min and max are a zoomed viewport's window, narrower
/// than the data: whatever lies outside it is not drawn, labelled or hit.
final class ChartKitPlotLayout {
  ChartKitPlotLayout({
    required this.size,
    required this.axes,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    this.inset = 0,
    this.direction = TextDirection.ltr,
    this.titleInsets = EdgeInsets.zero,
    this.windowed = false,
  }) : yAtEnd = _atEnd(axes, direction),
       plot = _plotOf(size, axes, direction, titleInsets) {
    data = Rect.fromLTRB(
      plot.left + inset,
      plot.top + inset,
      math.max(plot.left + inset, plot.right - inset),
      math.max(plot.top + inset, plot.bottom - inset),
    );
  }

  static bool _atEnd(ChartKitAxes axes, TextDirection direction) =>
      switch (axes.yLabelsSide) {
        null => axes.yLabelsAtEnd,
        ChartKitAxisSide.end => direction == TextDirection.ltr,
        ChartKitAxisSide.start => direction == TextDirection.rtl,
      };

  static Rect _plotOf(
    Size size,
    ChartKitAxes axes,
    TextDirection direction,
    EdgeInsets titles,
  ) {
    final atEnd = _atEnd(axes, direction);
    final left =
        titles.left + (atEnd ? 0 : math.min(axes.yLabelWidth, size.width));
    return Rect.fromLTRB(
      left,
      titles.top,
      math.max(
        left,
        math.max(
              atEnd ? 0 : axes.yLabelWidth,
              size.width - (atEnd ? axes.yLabelWidth : 0),
            ) -
            titles.right,
      ),
      math.max(
        titles.top,
        math.max(0, size.height - axes.xLabelHeight) - titles.bottom,
      ),
    );
  }

  final Size size;
  final ChartKitAxes axes;

  /// The ambient direction (the plot itself is always left to right); it
  /// decides which physical side a logical one is.
  final TextDirection direction;

  /// Room taken by axis titles, outside the figures.
  final EdgeInsets titleInsets;

  /// Whether the value axis' figures stand on the plot's right edge, after
  /// resolving [ChartKitAxes.yLabelsSide] against [direction].
  final bool yAtEnd;
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final double inset;
  final Rect plot;
  late final Rect data;

  /// Whether the bounds are a window narrower than the data's.
  final bool windowed;

  /// Min x at the left of [data], max x at the right. A span of zero centres.
  double xOf(double x) => maxX == minX
      ? data.center.dx
      : data.left + (x - minX) / (maxX - minX) * data.width;

  /// Min y at the bottom of [data], max y at the top.
  double yOf(double y) => maxY == minY
      ? data.center.dy
      : data.bottom - (y - minY) / (maxY - minY) * data.height;

  /// The data x at pixel [dx]: the inverse of [xOf].
  double xAt(double dx) => data.width <= 0
      ? minX
      : minX + (dx - data.left) / data.width * (maxX - minX);

  /// The data y at pixel [dy]: the inverse of [yOf].
  double yAt(double dy) => data.height <= 0
      ? minY
      : minY + (data.bottom - dy) / data.height * (maxY - minY);

  /// Whether x lies inside the bounds (always true unless [windowed]).
  bool showsX(double x) => !windowed || (x >= minX && x <= maxX);

  Offset offsetOf(ChartKitPoint p) => Offset(xOf(p.x), yOf(p.y));

  /// Index of the point whose x is nearest to [dx], or null when [dx] is
  /// outside the plot or there are no points. Ties go to the earlier point.
  int? nearestIndex(List<ChartKitPoint> points, double dx) =>
      nearestOf([for (final p in points) p.x], dx);

  /// [nearestIndex] over bare x values.
  int? nearestOf(List<double> xs, double dx) {
    if (xs.isEmpty || dx < plot.left || dx > plot.right) return null;
    var best = windowed ? -1 : 0;
    var bestGap = double.infinity;
    for (var i = 0; i < xs.length; i++) {
      if (!showsX(xs[i])) continue;
      final gap = (xOf(xs[i]) - dx).abs();
      if (gap < bestGap) {
        best = i;
        bestGap = gap;
      }
    }
    return best < 0 ? null : best;
  }

  /// Where the horizontal rules (and value figures) stand: every multiple of
  /// [ChartKitAxes.yGridInterval] inside the bounds, else the axes' y values.
  late final List<double> yTicks =
      _ticks(axes.yGridInterval, minY, maxY) ??
      (windowed
          ? [
              for (final y in axes.yValues)
                if (y >= minY && y <= maxY) y,
            ]
          : axes.yValues);

  /// Where the vertical grid rules stand; empty when none is asked for.
  late final List<double> xGridTicks = [
    for (final x
        in _ticks(
              axes.xGridInterval ?? (axes.showXGrid == null ? null : 1),
              minX,
              maxX,
            ) ??
            const <double>[])
      if (axes.showXGrid?.call(x) ?? true) x,
  ];

  static List<double>? _ticks(double? step, double lo, double hi) {
    if (step == null || !(step > 0) || !(hi >= lo)) return null;
    final first = (lo / step).ceil();
    final count = (hi / step).floor() - first + 1;
    if (count <= 0) return const [];
    final stride = (count / 512).ceil();
    return [for (var i = 0; i < count; i += stride) (first + i) * step];
  }

  /// Whether a painter that drew [other] would draw the same positions.
  bool sameGeometry(ChartKitPlotLayout other) =>
      size == other.size &&
      plot == other.plot &&
      data == other.data &&
      minX == other.minX &&
      maxX == other.maxX &&
      minY == other.minY &&
      maxY == other.maxY &&
      direction == other.direction &&
      windowed == other.windowed;
}
