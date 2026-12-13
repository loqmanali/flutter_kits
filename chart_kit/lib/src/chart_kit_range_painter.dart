import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';

import 'chart_kit_plot_layout.dart';
import 'chart_kit_range_series.dart';
import 'chart_kit_window.dart';

/// Paints each interval as a fully round capsule of [width], from its low end
/// to its high end. The selected index (null reads as the last) is drawn in
/// the series colour, the rest muted.
final class ChartKitRangePainter extends CustomPainter {
  ChartKitRangePainter({
    required this.series,
    required this.layout,
    required this.width,
    required this.selection,
  }) : super(repaint: selection);

  final ChartKitRangeSeries series;
  final ChartKitPlotLayout layout;
  final double width;
  final ValueListenable<int?> selection;

  int? get selected => series.points.isEmpty
      ? null
      : selection.value ?? series.points.length - 1;

  /// The capsule of point [index].
  RRect rectFor(int index) {
    final p = series.points[index];
    final x = layout.xOf(p.x);
    return RRect.fromLTRBR(
      x - width / 2,
      layout.yOf(p.high),
      x + width / 2,
      layout.yOf(p.low),
      Radius.circular(width / 2),
    );
  }

  /// The colour point [index] is drawn in right now.
  Color colorOf(int index) => index == selected ? series.color : series.resting;

  /// The capsules worth painting: all, or those in a zoomed window (one
  /// beside it each side).
  ({int start, int end}) get visible {
    final points = series.points;
    final w = layout.windowed && chartKitAscending(points, (p) => p.x)
        ? chartKitWindowOf(
            points.length,
            (i) => points[i].x,
            layout.minX,
            layout.maxX,
          )
        : null;
    return w ?? (start: 0, end: points.length);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final range = visible;
    for (var i = range.start; i < range.end; i++) {
      canvas.drawRRect(rectFor(i), Paint()..color = colorOf(i));
    }
  }

  @override
  bool shouldRepaint(ChartKitRangePainter old) =>
      !old.layout.sameGeometry(layout) ||
      old.series != series ||
      old.width != width;
}
