import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;

import 'chart_kit_candle_data.dart';
import 'chart_kit_candle_style.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_window.dart';

/// Paints candles in four calls at most: every up body in one path, every
/// down body in one, and each colour's wicks in one `drawRawPoints` pass. A
/// flat candle (open equals close) is a [ChartKitCandleStyle.wickWidth] line
/// across the body's width. A wick stops at the body, so a hollow body is
/// empty.
final class ChartKitCandlePainter extends CustomPainter {
  const ChartKitCandlePainter({
    required this.candles,
    required this.layout,
    required this.style,
    required this.upColor,
    required this.downColor,
    this.minGap = double.infinity,
  });

  final List<ChartKitCandle> candles;
  final ChartKitPlotLayout layout;
  final ChartKitCandleStyle style;
  final Color upColor;
  final Color downColor;

  /// The least x distance between two candles, in data units.
  final double minGap;

  /// The body width in pixels for [layout]: [ChartKitCandleStyle.bodyWidth],
  /// narrowed to what the neighbours leave.
  static double bodyWidthOf(
    ChartKitPlotLayout layout,
    ChartKitCandleStyle style,
    double minGap,
  ) {
    final span = layout.maxX - layout.minX;
    if (span <= 0 || !minGap.isFinite) return style.bodyWidth;
    final slot = minGap / span * layout.data.width * style.slotFill;
    return math.max(style.minBodyWidth, math.min(style.bodyWidth, slot));
  }

  /// The body of candle [index]: zero tall when flat.
  Rect bodyRect(int index) {
    final c = candles[index];
    final x = layout.xOf(c.x);
    final w = bodyWidthOf(layout, style, minGap);
    return Rect.fromLTRB(
      x - w / 2,
      layout.yOf(math.max(c.open, c.close)),
      x + w / 2,
      layout.yOf(math.min(c.open, c.close)),
    );
  }

  /// The wick of candle [index] as [upper top, upper bottom, lower top,
  /// lower bottom] y values at its x; a zero-length half is left out.
  List<double> wickYs(int index) {
    final c = candles[index];
    final body = bodyRect(index);
    return [
      if (layout.yOf(c.top) < body.top) ...[layout.yOf(c.top), body.top],
      if (layout.yOf(c.bottom) > body.bottom) ...[
        body.bottom,
        layout.yOf(c.bottom),
      ],
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final upBodies = Path();
    final downBodies = Path();
    final upLines = <double>[];
    final downLines = <double>[];
    final hollow = style.hollowUp;
    var ups = 0;
    var downs = 0;
    final h = style.hollowBorder / 2;
    final range =
        (layout.windowed && chartKitAscending(candles, (c) => c.x)
            ? chartKitWindowOf(
                candles.length,
                (i) => candles[i].x,
                layout.minX,
                layout.maxX,
              )
            : null) ??
        (start: 0, end: candles.length);
    for (var i = range.start; i < range.end; i++) {
      final c = candles[i];
      if (!c.isDrawable) continue;
      final lines = c.isUp ? upLines : downLines;
      final body = bodyRect(i);
      final x = layout.xOf(c.x);
      final ys = wickYs(i);
      for (var k = 0; k < ys.length; k += 2) {
        lines.addAll([x, ys[k], x, ys[k + 1]]);
      }
      if (c.isFlat) {
        lines.addAll([body.left, body.top, body.right, body.top]);
      } else if (c.isUp && hollow) {
        ups++;
        upBodies.addRect(
          Rect.fromLTRB(
            body.left + h,
            body.top + h,
            math.max(body.left + h, body.right - h),
            math.max(body.top + h, body.bottom - h),
          ),
        );
      } else {
        c.isUp ? ups++ : downs++;
        (c.isUp ? upBodies : downBodies).addRRect(
          RRect.fromRectAndRadius(body, Radius.circular(style.bodyRadius)),
        );
      }
    }
    if (ups > 0) {
      canvas.drawPath(
        upBodies,
        Paint()
          ..color = upColor
          ..style = hollow ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = style.hollowBorder,
      );
    }
    if (downs > 0) canvas.drawPath(downBodies, Paint()..color = downColor);
    _lines(canvas, upLines, upColor);
    _lines(canvas, downLines, downColor);
  }

  void _lines(Canvas canvas, List<double> xy, Color color) {
    if (xy.isEmpty) return;
    canvas.drawRawPoints(
      PointMode.lines,
      Float32List.fromList(xy),
      Paint()
        ..color = color
        ..strokeWidth = style.wickWidth,
    );
  }

  @override
  bool shouldRepaint(ChartKitCandlePainter old) =>
      !identical(old.candles, candles) ||
      !old.layout.sameGeometry(layout) ||
      old.style != style ||
      old.upColor != upColor ||
      old.downColor != downColor ||
      old.minGap != minGap;
}
