import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;

import 'chart_kit_plot_layout.dart';
import 'chart_kit_scatter_model.dart';
import 'chart_kit_scatter_shape.dart';
import 'chart_kit_window.dart';

/// Paints a scatter: one call per (colour, radius, shape) bucket. Circles
/// are one round-capped `drawRawPoints` pass; every other shape is one filled
/// path of all its polygons. The selection is drawn on its own layer, not
/// here.
final class ChartKitScatterPainter extends CustomPainter {
  const ChartKitScatterPainter({required this.model, required this.layout});

  final ChartKitScatterModel model;
  final ChartKitPlotLayout layout;

  /// The members of [b] to draw: all, or those a zoomed window can show
  /// (found by binary search in the bucket's own x order, a mark's radius
  /// included).
  Int32List idsOf(ChartKitScatterBucket b) {
    if (!layout.windowed) return b.ids;
    final reach = b.radius / layout.data.width * (layout.maxX - layout.minX);
    final w = chartKitWindowOf(
      b.byX.length,
      (i) => model.xs[b.byX[i]],
      layout.minX - reach,
      layout.maxX + reach,
      margin: 0,
    );
    return w == null ? b.ids : Int32List.sublistView(b.byX, w.start, w.end);
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in model.buckets) {
      if (b.radius <= 0) continue;
      final ids = idsOf(b);
      if (b.shape == ChartKitScatterShape.circle) {
        final raw = Float32List(ids.length * 2);
        for (var k = 0; k < ids.length; k++) {
          raw[2 * k] = layout.xOf(model.xs[ids[k]]);
          raw[2 * k + 1] = layout.yOf(model.ys[ids[k]]);
        }
        canvas.drawRawPoints(
          PointMode.points,
          raw,
          Paint()
            ..color = b.color
            ..strokeWidth = b.radius * 2
            ..strokeCap = StrokeCap.round,
        );
      } else {
        final path = Path();
        for (final i in ids) {
          path.addPolygon(
            b.shape.vertices(
              Offset(layout.xOf(model.xs[i]), layout.yOf(model.ys[i])),
              b.radius,
            ),
            true,
          );
        }
        canvas.drawPath(path, Paint()..color = b.color);
      }
    }
  }

  @override
  bool shouldRepaint(ChartKitScatterPainter old) =>
      !identical(old.model, model) || !old.layout.sameGeometry(layout);
}
