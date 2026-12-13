import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;

import 'chart_kit_plot_layout.dart';

/// The selected candle's column: a translucent band over the plot's full
/// height, centred on [x]. Paints nothing else.
final class ChartKitCandleHighlightPainter extends CustomPainter {
  const ChartKitCandleHighlightPainter({
    required this.layout,
    required this.x,
    required this.width,
    required this.color,
  });

  final ChartKitPlotLayout layout;
  final double x;
  final double width;
  final Color color;

  Rect get rect {
    final cx = layout.xOf(x);
    return Rect.fromLTRB(
      cx - width / 2,
      layout.plot.top,
      cx + width / 2,
      layout.plot.bottom,
    );
  }

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(rect, Paint()..color = color);

  @override
  bool shouldRepaint(ChartKitCandleHighlightPainter old) =>
      !old.layout.sameGeometry(layout) ||
      old.x != x ||
      old.width != width ||
      old.color != color;
}
