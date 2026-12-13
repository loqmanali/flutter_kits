import 'dart:typed_data';

import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support_canvas.dart';

ChartKitPlotLayout window(
  double lo,
  double hi, {
  ChartKitAxes axes = const ChartKitAxes(),
  double minY = 0,
  double maxY = 10,
}) => ChartKitPlotLayout(
  size: const Size(400, 200),
  axes: axes,
  minX: lo,
  maxX: hi,
  minY: minY,
  maxY: maxY,
  windowed: true,
);

ChartKitViewportController bound([
  ChartKitViewportController? c,
  double lo = 0,
  double hi = 100,
]) =>
    (c ?? ChartKitViewportController())
      ..attach(ChartKitViewport(minX: lo, maxX: hi, minY: 0, maxY: 10));

void main() {
  group('layout under a window', () {
    test('x and y map the window onto the data area, and back', () {
      final l = window(40, 60);
      expect(l.xOf(40), 0);
      expect(l.xOf(50), 200);
      expect(l.xOf(60), 400);
      expect(l.xAt(200), 50);
      expect(l.yAt(l.yOf(7.5)), closeTo(7.5, 1e-9));
      expect(l.showsX(39.9), isFalse);
      expect(l.showsX(60), isTrue);
    });

    test('the grid recomputes for the window', () {
      const axes = ChartKitAxes(xGridInterval: 10, yGridInterval: 5);
      expect(window(0, 100, axes: axes).xGridTicks.length, 11);
      expect(window(40, 60, axes: axes).xGridTicks, [40, 50, 60]);
      expect(window(0, 100, axes: axes, minY: 4, maxY: 6).yTicks, [5]);
    });

    test('fixed value rules outside the window are dropped', () {
      const axes = ChartKitAxes(yValues: [0, 5, 10]);
      expect(window(0, 100, axes: axes, minY: 4, maxY: 6).yTicks, [5]);
    });

    test('touch finds the nearest stop inside the window only', () {
      final l = window(40, 60);
      final xs = <double>[39, 45, 90];
      expect(l.nearestOf(xs, 2), 1); // 39 is nearer, but off the window
      expect(l.nearestOf(<double>[39, 90], 2), isNull);
    });
  });

  group('controller', () {
    test('clamps to the data and to the span limits', () {
      final c = bound(ChartKitViewportController(minSpan: 10, maxSpan: 60));
      c.zoomTo(const ChartKitViewport(minX: -50, maxX: 20));
      expect(c.window.minX, 0); // slid in, span kept
      expect(c.window.spanX, 60); // 70 limited to maxSpan
      c.zoomTo(const ChartKitViewport(minX: 50, maxX: 52));
      expect(c.window.spanX, 10); // minSpan
      expect(c.window.minX, closeTo(46, 1e-9));
      c.zoomTo(const ChartKitViewport(minX: 95, maxX: 130));
      expect(c.window.maxX, 100);
      expect(c.window.spanX, 35);
    });

    test('panBy stops at the data edge; reset and fit', () {
      final c = bound(
        ChartKitViewportController(
          initial: const ChartKitViewport(minX: 40, maxX: 60),
        ),
      );
      expect(c.window.minX, 40);
      c.panBy(100);
      expect((c.window.minX, c.window.maxX), (80, 100));
      c.panBy(-500);
      expect((c.window.minX, c.window.maxX), (0, 20));
      c.fit();
      expect(c.window.spanX, 100);
      expect(c.isZoomed, isFalse);
      c.reset();
      expect(c.window.minX, 40);
      expect(c.isZoomed, isTrue);
    });

    test('zoomBy keeps the anchor where it stands; y only when asked', () {
      final c = bound()..zoomBy(2, x: 25);
      expect(c.window.spanX, 50);
      expect(c.window.minX, 12.5);
      expect(c.window.spanY, 10);
      c.zoomBy(2, x: 25, y: 5);
      expect(c.window.spanY, 5);
      expect((c.window.minY! + c.window.maxY!) / 2, 5);
    });

    test('scaleFrom moves the pinched data point with the fingers', () {
      const data = Rect.fromLTWH(0, 0, 400, 200);
      const from = ChartKitViewport(minX: 0, maxX: 100, minY: 0, maxY: 10);
      final c = bound()
        ..scaleFrom(
          from,
          data: data,
          focalStart: const Offset(200, 100),
          focal: const Offset(200, 100),
          scale: 2,
        );
      expect((c.window.minX, c.window.maxX), (25, 75));
      c.scaleFrom(
        from,
        data: data,
        focalStart: const Offset(200, 100),
        focal: const Offset(100, 100),
        scale: 2,
      );
      // x = 50 now stands under 100 px (a quarter along).
      expect(c.window.minX + .25 * c.window.spanX, closeTo(50, 1e-9));
    });

    test('notifies on a change only', () {
      var n = 0;
      final c = bound()..addListener(() => n++);
      c.zoomTo(const ChartKitViewport(minX: 0, maxX: 100));
      expect(n, 0);
      c.zoomTo(const ChartKitViewport(minX: 10, maxX: 20));
      expect(n, 1);
    });
  });

  group('only the window is painted', () {
    final points = [
      for (var i = 0; i < 10000; i++) ChartKitPoint(i * 1.0, (i % 7) * 1.0),
    ];
    ChartKitLineSeries dotted() => ChartKitLineSeries(
      points: points,
      color: const Color(0xFF000000),
      strokeWidth: 2,
      dotRadius: 3,
    );

    int dotsOf(ChartKitPlotLayout l) {
      final c = RecordingCanvas();
      ChartKitLinePainter(series: [dotted()], layout: l).paint(c, l.size);
      final raw = c.calls.firstWhere((e) => e.$1.contains('drawRawPoints'));
      return (raw.$2[1] as Float32List).length ~/ 2;
    }

    test('a line draws the points in the window and one beside it', () {
      final whole = ChartKitPlotLayout(
        size: const Size(400, 200),
        axes: const ChartKitAxes(),
        minX: 0,
        maxX: 9999,
        minY: 0,
        maxY: 7,
      );
      expect(dotsOf(whole), 10000);
      // x 4000..4099 holds 100 points; the neighbours add two.
      expect(dotsOf(window(4000, 4099, maxY: 7)), 102);
      expect(
        ChartKitLinePainter(
          series: [dotted()],
          layout: window(4000, 4099, maxY: 7),
        ).offsetsFor(0).length,
        102,
      );
    });

    test('a bar chart builds the rods of the window only', () {
      final bars = [
        for (var i = 0; i < 5000; i++)
          ChartKitBar(value: 1.0 + i % 5, color: const Color(0xFF123456)),
      ];
      final geo = ChartKitBarGeometry(
        layout: window(1000, 1049, maxY: 6),
        barWidth: 4,
        bars: bars,
      );
      final built = [
        for (var g = 0; g < geo.rods.length; g++)
          if (geo.rods[g].isNotEmpty) g,
      ];
      expect(built.first, 999);
      expect(built.last, 1050);
      expect(built.length, 52);
    });

    test('candles and ranges outside the window are skipped', () {
      final candles = [
        for (var i = 0; i < 1000; i++)
          ChartKitCandle(i * 1.0, 5, 8, 2, 6 + (i % 2)),
      ];
      final rc = RecordingCanvas();
      ChartKitCandlePainter(
        candles: candles,
        layout: window(100, 109, maxY: 10),
        style: const ChartKitCandleStyle(),
        upColor: const Color(0xFF00AA00),
        downColor: const Color(0xFFAA0000),
      ).paint(rc, const Size(400, 200));
      var wicks = 0;
      for (final e in rc.calls.where((e) => e.$1.contains('drawRawPoints'))) {
        wicks += (e.$2[1] as Float32List).length ~/ 4;
      }
      // Two wick halves for each of the 10 candles inside and 2 beside it.
      expect(wicks, 24);
      final range = ChartKitRangePainter(
        series: ChartKitRangeSeries(
          points: [
            for (var i = 0; i < 1000; i++) ChartKitRangePoint(i * 1.0, 2, 8),
          ],
          color: const Color(0xFF000000),
        ),
        layout: window(100, 109),
        width: 6,
        selection: ValueNotifier<int?>(null),
      );
      expect(range.visible, (start: 99, end: 111));
    });

    test('a scatter draws the points in the window and none beside it', () {
      final model = ChartKitScatterModel([
        ChartKitScatterSeries(
          color: const Color(0xFF000000),
          radius: 3,
          points: [
            for (var i = 0; i < 4000; i++)
              ChartKitScatterPoint(i * 1.0, (i % 9) * 1.0),
          ],
        ),
      ]);
      final c = RecordingCanvas();
      final l = window(1000, 1099, maxY: 9);
      ChartKitScatterPainter(model: model, layout: l).paint(c, l.size);
      final raw = c.calls.firstWhere((e) => e.$1.contains('drawRawPoints'));
      // 100 inside; the bubble's own radius reaches one more each side.
      expect(
        (raw.$2[1] as Float32List).length ~/ 2,
        inInclusiveRange(100, 102),
      );
    });
  });
}
