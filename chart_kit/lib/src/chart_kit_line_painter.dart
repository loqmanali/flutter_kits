import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';

import 'chart_kit_between_area.dart';
import 'chart_kit_dash.dart';
import 'chart_kit_dash_phase.dart';
import 'chart_kit_dots.dart';
import 'chart_kit_line_series.dart';
import 'chart_kit_point.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_line_shape.dart';
import 'chart_kit_shapes.dart';
import 'chart_kit_window.dart';

/// Paints resolved series (colour and width set) into [layout]: the areas
/// between series first, then each series' fill, its line, its dots.
///
/// A point with no value breaks its series into runs; each run is drawn on
/// its own (the line, the fill and the dashes' phase all restart), and only
/// points with values get a dot. A curved or stepped series is turned once,
/// per paint, into a dense polyline that its fill, its dashes and the areas
/// between series all follow.
final class ChartKitLinePainter extends CustomPainter {
  const ChartKitLinePainter({
    required this.series,
    required this.layout,
    this.betweenAreas = const [],
  });

  final List<ChartKitLineSeries> series;
  final ChartKitPlotLayout layout;
  final List<ChartKitBetweenArea> betweenAreas;

  /// The points of series [index] worth mapping: all of them, or - in a
  /// zoomed window, when the series runs in ascending x - those inside it
  /// and the neighbour each side that its line still reaches (two for a
  /// monotone curve, whose tangent reads both). O(log n) to find.
  List<ChartKitPoint> pointsFor(int index) {
    final w = _windowOf(index);
    return w == null
        ? series[index].points
        : series[index].points.sublist(w.start, w.end);
  }

  ({int start, int end})? _windowOf(int index) {
    final points = series[index].points;
    if (!layout.windowed ||
        points.length < 4 ||
        !chartKitAscending(points, (p) => p.x)) {
      return null;
    }
    return chartKitWindowOf(
      points.length,
      (i) => points[i].x,
      layout.minX,
      layout.maxX,
      margin: series[index].shape == ChartKitLineShape.monotoneCurve ? 2 : 1,
    );
  }

  /// How far along its run the first point [pointsFor] keeps stands, in
  /// pixels: where a dash pattern must start for the dashes to stay put as
  /// the window pans. Zero outside a window.
  double _phaseOf(int index) {
    final w = _windowOf(index);
    final span = layout.maxX - layout.minX, rise = layout.maxY - layout.minY;
    if (w == null || w.start == 0 || !(span > 0) || !(rise > 0)) return 0;
    final s = series[index];
    return chartKitDashPhase(
      s.points,
      w.start,
      layout.data.width / span,
      layout.data.height / rise,
      s.shape,
    );
  }

  /// Pixel position of every point of series [index] that [pointsFor]
  /// keeps (a gap is not finite).
  List<Offset> offsetsFor(int index) => [
    for (final p in pointsFor(index)) layout.offsetOf(p),
  ];

  /// The polylines series [index] is drawn as: its runs of points, each in
  /// the series' shape.
  List<List<Offset>> runsFor(int index) => [
    for (final run in chartKitRuns(offsetsFor(index)))
      chartKitShaped(series[index].shape, run),
  ];

  /// The polygon between run [from] of one series and run [to] of another
  /// over the x they share, or null when they share none.
  static List<Offset>? _between(List<Offset> from, List<Offset> to) {
    final lo = from.first.dx > to.first.dx ? from.first.dx : to.first.dx;
    final hi = from.last.dx < to.last.dx ? from.last.dx : to.last.dx;
    if (!(lo < hi)) return null;
    final a = chartKitClipX(from, lo, hi);
    final b = chartKitClipX(to, lo, hi);
    if (a.length < 2 || b.length < 2) return null;
    return [...a, ...b.reversed];
  }

  void _paintAreas(Canvas canvas, List<List<List<Offset>>> shaped) {
    for (final area in betweenAreas) {
      final f = area.fromSeries, t = area.toSeries;
      if (f < 0 || t < 0 || f >= shaped.length || t >= shaped.length) continue;
      final gradient = area.gradient;
      final color = area.color;
      if (gradient == null && color == null) continue;
      final path = Path();
      for (final a in shaped[f]) {
        for (final b in shaped[t]) {
          final polygon = _between(a, b);
          if (polygon != null) path.addPolygon(polygon, true);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color ?? const Color(0xFF000000)
          ..shader = gradient?.createShader(layout.plot),
      );
    }
  }

  /// The ground between each run and the level [edge], one path for all.
  void _fill(
    Canvas canvas,
    List<List<Offset>> runs,
    Gradient? fill,
    double edge,
  ) {
    if (fill == null) return;
    final area = Path();
    var any = false;
    for (final run in runs) {
      if (run.length < 2) continue;
      any = true;
      area.addPolygon([
        Offset(run.first.dx, edge),
        ...run,
        Offset(run.last.dx, edge),
      ], true);
    }
    if (any) {
      canvas.drawPath(area, Paint()..shader = fill.createShader(layout.plot));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final all = [for (var i = 0; i < series.length; i++) offsetsFor(i)];
    final raw = [for (final o in all) chartKitRuns(o)];
    final shaped = [
      for (var i = 0; i < series.length; i++)
        [for (final run in raw[i]) chartKitShaped(series[i].shape, run)],
    ];
    if (betweenAreas.isNotEmpty) _paintAreas(canvas, shaped);
    for (var i = 0; i < series.length; i++) {
      final runs = shaped[i];
      if (runs.isEmpty) continue;
      final s = series[i];
      _fill(canvas, runs, s.fill, layout.data.bottom);
      _fill(canvas, runs, s.aboveFill, layout.data.top);
      final width = s.strokeWidth!;
      if (width > 0) {
        final paint = Paint()
          ..color = s.color!
          ..strokeWidth = width
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final gradient = s.gradient;
        if (gradient != null) paint.shader = gradient.createShader(layout.plot);
        final dash = s.dash ?? const <double>[];
        final lone = <Offset>[];
        final line = Path();
        // The window's first run carries on a longer line: its dashes keep
        // the phase they have from the line's own start.
        final phase = dash.isEmpty || !layout.windowed || all[i].isEmpty
            ? 0.0
            : (all[i].first.dx.isFinite && all[i].first.dy.isFinite
                  ? _phaseOf(i)
                  : 0.0);
        for (var k = 0; k < runs.length; k++) {
          final run = runs[k];
          if (run.length == 1) {
            lone.add(run.first);
          } else {
            chartKitDashed(run, dash, line, k == 0 ? phase : 0);
          }
        }
        if (lone.isNotEmpty) canvas.drawPoints(PointMode.points, lone, paint);
        if (lone.length < runs.length) canvas.drawPath(line, paint);
      }
      final whole = raw[i].length == 1 && identical(raw[i].first, all[i]);
      chartKitDots(
        canvas,
        whole ? all[i] : [for (final run in raw[i]) ...run],
        radius: s.dotRadius,
        color: s.dotColor ?? s.color!,
        ring: s.dotStrokeColor,
        ringWidth: s.dotStrokeWidth,
        hollow: s.hollow ?? false,
        border: s.hollowBorder,
      );
    }
  }

  @override
  bool shouldRepaint(ChartKitLinePainter old) =>
      !old.layout.sameGeometry(layout) ||
      !listEquals(old.series, series) ||
      !listEquals(old.betweenAreas, betweenAreas);
}
