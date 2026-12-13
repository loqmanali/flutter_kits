import 'dart:math' as math;

import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support_canvas.dart';

const _size = Size(200, 100);

ChartKitPlotLayout _window(double lo, double hi) => ChartKitPlotLayout(
  size: _size,
  axes: const ChartKitAxes(),
  minX: lo,
  maxX: hi,
  minY: 0,
  maxY: 10,
  windowed: true,
);

/// Where each dash of the series, painted in [layout], starts, as data x/y.
List<Offset> _dashStarts(ChartKitLineSeries series, ChartKitPlotLayout layout) {
  final rec = RecordingCanvas();
  ChartKitLinePainter(series: [series], layout: layout).paint(rec, _size);
  return [
    for (final m in rec.paths.single.computeMetrics())
      Offset(
        layout.xAt(m.getTangentForOffset(0)!.position.dx),
        layout.yAt(m.getTangentForOffset(0)!.position.dy),
      ),
  ];
}

void main() {
  // A zig-zag of 400 readings, 8 units of x across the 200 px.
  final series = ChartKitLineSeries(
    points: [
      for (var i = 0; i < 400; i++)
        ChartKitPoint(i.toDouble(), i.isEven ? 2 : 7),
    ],
    color: const Color(0xFF000000),
    strokeWidth: 2,
    dash: const [6, 4],
  );

  for (final shape in [
    ChartKitLineShape.straight,
    ChartKitLineShape.stepAfter,
  ]) {
    test('panning does not move a dash along the line (${shape.name})', () {
      final s = ChartKitLineSeries(
        points: series.points,
        color: series.color,
        strokeWidth: 2,
        dash: series.dash,
        shape: shape,
      );
      const span = 8.0;
      final a = _window(100.3, 100.3 + span);
      final starts = _dashStarts(s, a);
      expect(starts.length, greaterThan(10));
      for (final step in [0.37, 1.0, 2.5]) {
        final b = _window(100.3 + step, 100.3 + step + span);
        final other = _dashStarts(s, b);
        var matched = 0;
        for (final p in starts) {
          if (p.dx < 100.3 + step + 1 || p.dx > 100.3 + span - 1) continue;
          final sx = a.data.width / span;
          final sy = a.data.height / 10;
          final near = other.any(
            (q) =>
                math.max(
                  ((q.dx - p.dx) * sx).abs(),
                  ((q.dy - p.dy) * sy).abs(),
                ) <
                1e-3,
          );
          expect(near, true, reason: 'dash at $p moved after panning $step');
          matched++;
        }
        expect(matched, greaterThan(5));
      }
    });
  }
}
