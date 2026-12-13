import 'package:flutter/widgets.dart';

import 'chart_kit_annotations.dart';
import 'chart_kit_plot_layout.dart';

/// Where annotations stand in a layout.
extension ChartKitAnnotationGeometry on ChartKitPlotLayout {
  /// The two ends of [line] across the plot, or null when its value lies
  /// outside the chart's bounds.
  ({Offset a, Offset b})? segmentOf(ChartKitReferenceLine line) {
    final v = line.value;
    if (line.axis == Axis.horizontal) {
      if (v < minY || v > maxY) return null;
      final y = yOf(v);
      return (a: Offset(plot.left, y), b: Offset(plot.right, y));
    }
    if (v < minX || v > maxX) return null;
    final x = xOf(v);
    return (a: Offset(x, plot.top), b: Offset(x, plot.bottom));
  }

  /// The rectangle [band] fills, clamped to the bounds (a span that reaches
  /// a bound reaches the plot's edge), or null when it lies outside them.
  Rect? rectOf(ChartKitBand band) {
    final lo = band.from < band.to ? band.from : band.to;
    final hi = band.from < band.to ? band.to : band.from;
    if (band.axis == Axis.horizontal) {
      if (hi < minY || lo > maxY) return null;
      return Rect.fromLTRB(
        plot.left,
        hi >= maxY ? plot.top : yOf(hi),
        plot.right,
        lo <= minY ? plot.bottom : yOf(lo),
      );
    }
    if (hi < minX || lo > maxX) return null;
    return Rect.fromLTRB(
      lo <= minX ? plot.left : xOf(lo),
      plot.top,
      hi >= maxX ? plot.right : xOf(hi),
      plot.bottom,
    );
  }
}
