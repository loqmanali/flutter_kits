import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';

import 'chart_kit_annotation_geometry.dart';
import 'chart_kit_border.dart';
import 'chart_kit_dash.dart';
import 'chart_kit_plot_layout.dart';

/// Horizontal rules across the plot at the axes' y values. [dash] is dash
/// then gap; empty draws solid.
final class ChartKitGridPainter extends CustomPainter {
  const ChartKitGridPainter({
    required this.layout,
    required this.color,
    required this.width,
    required this.dash,
    this.borderColor,
  });

  final ChartKitPlotLayout layout;
  final Color color;
  final double width;
  final List<double> dash;

  /// The border's colour when [ChartKitAxes.border] sets none.
  final Color? borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final annotations = layout.axes.annotations;
    if (annotations != null) {
      for (final band in annotations.bands) {
        final rect = layout.rectOf(band);
        if (rect != null) canvas.drawRect(rect, Paint()..color = band.color);
      }
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final rules = Path();
    for (final value in layout.yTicks) {
      final y = layout.yOf(value);
      chartKitDashed(
        [Offset(layout.plot.left, y), Offset(layout.plot.right, y)],
        dash,
        rules,
      );
    }
    for (final x in layout.xGridTicks) {
      final px = layout.xOf(x);
      chartKitDashed(
        [Offset(px, layout.plot.top), Offset(px, layout.plot.bottom)],
        dash,
        rules,
      );
    }
    canvas.drawPath(rules, paint);
    final xRules = Path();
    final xDash = layout.axes.xRuleDash ?? const <double>[];
    for (final x in layout.axes.xRules) {
      if (!layout.showsX(x)) continue;
      final px = layout.xOf(x);
      chartKitDashed(
        [Offset(px, layout.plot.top), Offset(px, layout.plot.bottom)],
        xDash,
        xRules,
      );
    }
    canvas.drawPath(xRules, paint);
    if (annotations != null) {
      for (final line in annotations.lines) {
        final seg = layout.segmentOf(line);
        if (seg == null) continue;
        final path = Path();
        chartKitDashed([seg.a, seg.b], line.dash ?? const [], path);
        canvas.drawPath(
          path,
          Paint()
            ..color = line.color
            ..strokeWidth = line.width
            ..style = PaintingStyle.stroke,
        );
      }
    }
    final border = layout.axes.border;
    if (border != null) _border(canvas, border);
  }

  /// Start and end are logical; the plot is left to right, so under a
  /// right-to-left ambient direction `start` is the physical right edge.
  void _border(Canvas canvas, ChartKitBorder border) {
    final p = layout.plot;
    final rtl = layout.direction == TextDirection.rtl;
    final left = rtl ? border.end : border.start;
    final right = rtl ? border.start : border.end;
    final paint = Paint()
      ..color = border.color ?? borderColor ?? color
      ..strokeWidth = border.width ?? width
      ..style = PaintingStyle.stroke;
    if (border.top) canvas.drawLine(p.topLeft, p.topRight, paint);
    if (border.bottom) canvas.drawLine(p.bottomLeft, p.bottomRight, paint);
    if (left) canvas.drawLine(p.topLeft, p.bottomLeft, paint);
    if (right) canvas.drawLine(p.topRight, p.bottomRight, paint);
  }

  @override
  bool shouldRepaint(ChartKitGridPainter old) =>
      !old.layout.sameGeometry(layout) ||
      old.layout.direction != layout.direction ||
      !listEquals(old.layout.yTicks, layout.yTicks) ||
      !listEquals(old.layout.xGridTicks, layout.xGridTicks) ||
      old.layout.axes.border != layout.axes.border ||
      old.borderColor != borderColor ||
      !_sameAnnotations(old.layout, layout) ||
      !listEquals(old.layout.axes.xRules, layout.axes.xRules) ||
      old.color != color ||
      old.width != width ||
      !listEquals(old.dash, dash);

  static bool _sameAnnotations(ChartKitPlotLayout a, ChartKitPlotLayout b) {
    final x = a.axes.annotations, y = b.axes.annotations;
    if (x == null || y == null) return x == y;
    return x.paintsLike(y);
  }
}
