import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_dash.dart';
import 'package:chart_kit/src/chart_kit_dots.dart';
import 'package:chart_kit/src/chart_kit_stops.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Counts canvas calls; everything else is ignored.
final class _Counting implements Canvas {
  final calls = <String, int>{};
  @override
  dynamic noSuchMethod(Invocation i) {
    calls.update(i.memberName.toString(), (v) => v + 1, ifAbsent: () => 1);
    return null;
  }
}

/// The dash helper this kit used before the single walk: a metric per
/// contour, one extracted path per dash.
Path _oldDashed(Path path, List<double> dash) {
  final out = Path();
  for (final metric in path.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      final end = d + dash[0];
      out.addPath(
        metric.extractPath(d, end > metric.length ? metric.length : end),
        Offset.zero,
      );
      d = end + dash[1];
    }
  }
  return out;
}

/// The stops as they were made before: every x against every point.
List<ChartKitStop> _oldStops(List<ChartKitLineSeries> series) {
  ChartKitMark mark(ChartKitLineSeries s, ChartKitPoint p) =>
      ChartKitMark(p, color: s.dotColor ?? s.color, hollow: s.hollow ?? false);
  if (series.length == 1) {
    return [
      for (final p in series.first.points)
        ChartKitStop(p.x, [mark(series.first, p)]),
    ];
  }
  final xs = {
    for (final s in series)
      for (final p in s.points) p.x,
  }.toList()..sort();
  return [
    for (final x in xs)
      ChartKitStop(x, [
        for (final s in series)
          for (final p in s.points)
            if (p.x == x) mark(s, p),
      ]),
  ];
}

ChartKitLineSeries _series(
  List<double> xs, {
  double phase = 0,
  Color color = const Color(0xFF2266CC),
  bool? hollow,
}) => ChartKitLineSeries(
  points: [
    for (final x in xs) ChartKitPoint(x, 100 + 30 * math.sin(x / 7 + phase)),
  ],
  color: color,
  strokeWidth: 2,
  hollow: hollow,
);

List<double> _range(int n) => [for (var i = 0; i < n; i++) i.toDouble()];

Widget _host(Widget child) => MaterialApp(
  theme: ThemeData(extensions: const [ChartKitTheme()]),
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, height: 240, child: child)),
  ),
);

double _length(Path p) => p.computeMetrics().fold(0.0, (a, m) => a + m.length);

void main() {
  group('stops', () {
    test('match the old algorithm, ties and gaps included', () {
      final a = _series([0, 1, 2, 2, 5], hollow: false);
      final b = _series([1, 2, 3, 5, 5.5], phase: 1, hollow: true);
      final c = _series([-0.0, 0, 9], phase: 2);
      for (final set in [
        [a],
        [a, b],
        [a, b, c],
        <ChartKitLineSeries>[],
        [_series([])],
      ]) {
        final got = chartKitStopsOf(set);
        final want = _oldStops(set);
        expect(got.length, want.length);
        for (var i = 0; i < got.length; i++) {
          expect(got[i].x, want[i].x);
          expect(got[i].marks.length, want[i].marks.length);
          for (var m = 0; m < got[i].marks.length; m++) {
            expect(got[i].marks[m].point, want[i].marks[m].point);
            expect(got[i].marks[m].color, want[i].marks[m].color);
            expect(got[i].marks[m].hollow, want[i].marks[m].hollow);
          }
        }
      }
    });

    test('2 series x 5000 points stay under a budget', () {
      final set = [_series(_range(5000)), _series(_range(5000), phase: 1)];
      final sw = Stopwatch()..start();
      final stops = chartKitStopsOf(set);
      expect(stops.length, 5000);
      expect(sw.elapsedMilliseconds, lessThan(150));
    });
  });

  group('dashes', () {
    // Skia's metrics are float-accurate (60 measures 59.999994); 1e-4 covers it.
    void same(List<Offset> pts, List<double> dash) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final old = _oldDashed(path, dash);
      final got = chartKitDashed(pts, dash);
      expect(_length(got), closeTo(_length(old), 1e-4));
      final a = old.computeMetrics().toList();
      final b = got.computeMetrics().toList();
      expect(b.length, a.length);
      for (var i = 0; i < a.length; i++) {
        expect(b[i].length, closeTo(a[i].length, 1e-4));
        final s = a[i].getTangentForOffset(0)!.position;
        final t = b[i].getTangentForOffset(0)!.position;
        expect((s - t).distance, lessThan(1e-4));
        final e = a[i].getTangentForOffset(a[i].length)!.position;
        final f = b[i].getTangentForOffset(b[i].length)!.position;
        expect((e - f).distance, lessThan(1e-4));
      }
    }

    test('match the old helper on lines and corners', () {
      same(const [Offset(0, 0), Offset(100, 0)], const [6, 4]);
      same(const [Offset(5, 5), Offset(5, 55)], const [3, 3]);
      // The 7-long dash starting at 8 spans the corner at 10.
      same(const [Offset(0, 0), Offset(10, 0), Offset(10, 30)], const [8, 3]);
      same(
        const [Offset(0, 0), Offset(7, 7), Offset(30, -4), Offset(31, 40)],
        const [6, 4],
      );
      // A dash ending exactly on a corner, and a repeated point.
      same(
        const [Offset(0, 0), Offset(10, 0), Offset(10, 0), Offset(10, 20)],
        const [10, 5],
      );
      same(const [Offset(0, 0), Offset(3, 0)], const [6, 4]);
    });

    test('a dash across a corner is one subpath', () {
      final path = chartKitDashed(
        const [Offset(0, 0), Offset(10, 0), Offset(10, 30)],
        const [14, 3],
      );
      expect(path.computeMetrics().first.length, closeTo(14, 1e-6));
    });

    test('no dash draws the polyline solid', () {
      final path = chartKitDashed(const [Offset(0, 0), Offset(4, 3)], const []);
      expect(_length(path), closeTo(5, 1e-6));
    });
  });

  group('dots', () {
    test('series dots use no drawCircle', () {
      final canvas = _Counting();
      final series = _series(_range(1000))
          .resolved(color: const Color(0xFF2266CC), strokeWidth: 2);
      final painter = ChartKitLinePainter(
        series: [
          ChartKitLineSeries(
            points: series.points,
            color: series.color,
            strokeWidth: 2,
            dotRadius: 3,
            dotStrokeWidth: 2,
            dotStrokeColor: const Color(0xFFFFFFFF),
          ),
        ],
        layout: ChartKitPlotLayout(
          size: const Size(360, 240),
          axes: const ChartKitAxes(),
          minX: 0,
          maxX: 999,
          minY: 60,
          maxY: 140,
        ),
      );
      painter.paint(canvas, const Size(360, 240));
      expect(canvas.calls['Symbol("drawCircle")'], isNull);
      expect(canvas.calls['Symbol("drawRawPoints")'], 2);
    });

    Future<ui.Image> render(void Function(Canvas) body, {int size = 40}) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
      body(canvas);
      return recorder.endRecording().toImage(size, size);
    }

    Future<List<int>> pixels(ui.Image image) async =>
        (await image.toByteData())!.buffer.asUint8List();

    int at(List<int> px, int x, int y, [int w = 40]) =>
        (px[(y * w + x) * 4] << 16) |
        (px[(y * w + x) * 4 + 1] << 8) |
        px[(y * w + x) * 4 + 2];

    for (final hollow in [false, true]) {
      test('one ${hollow ? 'hollow ' : ''}dot matches drawCircle', () async {
        const centre = Offset(20, 20);
        const blue = Color(0xFF2266CC);
        const white = Color(0xFFFFFFFF);
        const red = Color(0xFFCC2222);
        final fast = await pixels(
          await render(
            (c) => chartKitDots(
              c,
              const [centre],
              radius: 8,
              color: blue,
              ring: red,
              ringWidth: 3,
              hollow: hollow,
              border: 2,
            ),
          ),
        );
        final slow = await pixels(
          await render((c) {
            c.drawCircle(
              centre,
              9.5,
              Paint()
                ..color = red
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3,
            );
            if (hollow) {
              c.drawCircle(centre, 8, Paint()..color = red);
              c.drawCircle(
                centre,
                7,
                Paint()
                  ..color = blue
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2,
              );
            } else {
              c.drawCircle(centre, 8, Paint()..color = blue);
            }
          }),
        );
        int channel(int rgb, int shift) => (rgb >> shift) & 0xFF;
        for (final (x, y) in const [
          (20, 20), // centre
          (20, 13), // inside the dot, near its edge
          (20, 10), // the ring
          (20, 2), // outside
          (35, 35), // outside
        ]) {
          for (final shift in [0, 8, 16]) {
            expect(
              (channel(at(fast, x, y), shift) - channel(at(slow, x, y), shift))
                  .abs(),
              lessThanOrEqualTo(24),
              reason: 'pixel $x,$y channel $shift',
            );
          }
        }
        expect(at(fast, 2, 2), at(slow, 2, 2));
        expect(white, const Color(0xFFFFFFFF));
      });
    }

    test('zero radius draws nothing', () {
      final canvas = _Counting();
      chartKitDots(
        canvas,
        const [Offset(1, 1)],
        radius: 0,
        color: const Color(0xFF000000),
        ring: null,
        ringWidth: 0,
        hollow: false,
        border: 2,
      );
      expect(canvas.calls, isEmpty);
    });
  });

  group('identity', () {
    List<ChartKitLineSeries> data() => [
      _series(_range(800)),
      _series(_range(800), phase: 1),
    ];

    RenderCustomPaint series(WidgetTester t) => t
        .renderObjectList<RenderCustomPaint>(find.byType(CustomPaint))
        .firstWhere((r) => r.painter is ChartKitLinePainter);

    testWidgets('equal data keeps the drawing and does not repaint it', (
      t,
    ) async {
      await t.pumpWidget(_host(ChartKitLineChart(series: data())));
      final before = series(t);
      final drawn = recording(before);
      await t.pumpWidget(_host(ChartKitLineChart(series: data())));
      expect(identical(series(t), before), isTrue);
      expect(identical(recording(series(t)), drawn), isTrue);
      expect(series(t).isComplex, isTrue);
    });

    testWidgets('changed data repaints', (t) async {
      await t.pumpWidget(_host(ChartKitLineChart(series: data())));
      final before = series(t);
      final drawn = recording(before);
      final changed = data();
      await t.pumpWidget(
        _host(
          ChartKitLineChart(
            series: [_series(_range(800), phase: 3), changed.last],
          ),
        ),
      );
      expect(identical(recording(series(t)), drawn), isFalse);
    });
  });
}

/// What the repaint boundary round [r] last recorded: a repaint of its
/// content records a new picture, a clean boundary keeps the old one.
Object? recording(RenderCustomPaint r) {
  RenderObject? o = r;
  while (o != null && o is! RenderRepaintBoundary) {
    o = o.parent;
  }
  return (o! as RenderRepaintBoundary).debugLayer!.firstChild;
}
