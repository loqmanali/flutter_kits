import 'dart:typed_data';

import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_stops.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';
import 'support_canvas.dart';

const _nan = double.nan;
const _inf = double.infinity;

ChartKitLineSeries series(
  List<ChartKitPoint> p, {
  ChartKitLineShape shape = ChartKitLineShape.straight,
  Gradient? fill,
  Gradient? aboveFill,
  Gradient? gradient,
  double dotRadius = 0,
  List<double>? dash,
  Color color = const Color(0xFF000000),
}) => ChartKitLineSeries(
  points: p,
  color: color,
  strokeWidth: 2,
  dotRadius: dotRadius,
  fill: fill,
  aboveFill: aboveFill,
  gradient: gradient,
  shape: shape,
  dash: dash ?? const [],
);

const _gapped = [
  ChartKitPoint(0, 2),
  ChartKitPoint(1, 6),
  ChartKitPoint.gap(2),
  ChartKitPoint(3, 4),
  ChartKitPoint(4, 8),
];

void main() {
  const size = Size(200, 100);
  // x: 50 px a unit; y: 100 - 10 a unit.
  final layout = layoutOf(size, maxX: 4, maxY: 10);
  const wash = LinearGradient(colors: [Color(0x66FF0000), Color(0x00FF0000)]);

  RecordingCanvas paint(
    List<ChartKitLineSeries> s, [
    List<ChartKitBetweenArea> areas = const [],
  ]) {
    final rec = RecordingCanvas();
    ChartKitLinePainter(
      series: s,
      layout: layout,
      betweenAreas: areas,
    ).paint(rec, size);
    return rec;
  }

  group('gaps', () {
    test('a gap point has no value; gap equals gap', () {
      expect(const ChartKitPoint.gap(1).isGap, isTrue);
      expect(const ChartKitPoint(1, _inf).isGap, isTrue);
      expect(const ChartKitPoint(_nan, 1).isGap, isTrue);
      expect(const ChartKitPoint(1, 1).isGap, isFalse);
      expect(const ChartKitPoint.gap(1), const ChartKitPoint.gap(1));
      expect(series(_gapped), series(_gapped)); // an equal rebuild is equal
    });

    test('the line breaks: two contours, none crossing the gap', () {
      final rec = paint([series(_gapped)]);
      final line = rec.paths.single;
      final contours = line.computeMetrics().toList();
      expect(contours, hasLength(2));
      expect(contours[0].getTangentForOffset(0)!.position, const Offset(0, 80));
      final first = contours[0].extractPath(0, contours[0].length).getBounds();
      final second = contours[1].extractPath(0, contours[1].length).getBounds();
      expect(first.right, 50); // the run ends at x = 1
      expect(second.left, 150); // the next starts at x = 3
    });

    test('dots stand only where values exist', () {
      final rec = paint([series(_gapped, dotRadius: 3)]);
      final raw = rec.calls.where((c) => c.$1 == 'Symbol("drawRawPoints")');
      for (final c in raw) {
        final xs = c.$2[1] as Float32List;
        expect(xs, hasLength(8)); // four values, no gap
        expect(xs.every((v) => v.isFinite), isTrue);
      }
      expect(raw, isNotEmpty);
    });

    test('NaN and infinity are never painted', () {
      final rec = paint([
        series(
          const [
            ChartKitPoint(0, 1),
            ChartKitPoint(1, _nan),
            ChartKitPoint(2, _inf),
            ChartKitPoint(_nan, 3),
            ChartKitPoint(3, -_inf),
            ChartKitPoint(4, 5),
          ],
          dotRadius: 2,
          fill: wash,
        ),
      ]);
      for (final p in rec.paths) {
        final b = p.getBounds();
        expect(
          [b.left, b.top, b.right, b.bottom].every((v) => v.isFinite),
          isTrue,
        );
      }
      for (final c in rec.calls.where(
        (c) => c.$1 == 'Symbol("drawRawPoints")',
      )) {
        expect((c.$2[1] as Float32List).every((v) => v.isFinite), isTrue);
      }
    });

    test('a lone value between gaps is a dot of the line, not a path', () {
      final rec = paint([
        series(const [
          ChartKitPoint(0, 2),
          ChartKitPoint.gap(1),
          ChartKitPoint(2, 5),
          ChartKitPoint.gap(3),
        ]),
      ]);
      final names = [for (final c in rec.calls) c.$1];
      expect(names, ['Symbol("drawPoints")']);
      expect((rec.calls.single.$2[1] as List<Offset>), hasLength(2));
    });

    test('the fill closes per run and leaves the gap empty', () {
      final rec = paint([series(_gapped, fill: wash)]);
      final fill = rec.paths.first;
      expect(fill.computeMetrics().toList(), hasLength(2));
      expect(fill.contains(const Offset(25, 90)), isTrue); // under run one
      expect(fill.contains(const Offset(175, 90)), isTrue); // under run two
      expect(fill.contains(const Offset(100, 90)), isFalse); // the gap
      expect(rec.paints.first.shader, isNotNull);
    });

    test('an all-gap series draws nothing', () {
      expect(
        paint([
          series(const [ChartKitPoint.gap(0), ChartKitPoint.gap(1)]),
        ]).log,
        isEmpty,
      );
    });

    test('gap points are not stops', () {
      final one = chartKitStopsOf([series(_gapped)]);
      expect([for (final s in one) s.x], [0, 1, 3, 4]);
      final other = series(const [
        ChartKitPoint(1, 1),
        ChartKitPoint(2, 2),
        ChartKitPoint.gap(3),
      ]);
      final two = chartKitStopsOf([series(_gapped), other]);
      expect([for (final s in two) s.x], [0, 1, 2, 3, 4]);
      expect([for (final s in two) s.marks.length], [1, 2, 1, 1, 1]);
    });

    test('series out of x order give the same stops as ordered ones', () {
      const pts = [
        ChartKitPoint(2, 1),
        ChartKitPoint(1, 2),
        ChartKitPoint(3, 3),
      ];
      final shuffled = chartKitStopsOf([series(pts), series(_gapped)]);
      final ordered = chartKitStopsOf([
        series([...pts]..sort((a, b) => a.x.compareTo(b.x))),
        series(_gapped),
      ]);
      expect([for (final s in shuffled) s.x], [for (final s in ordered) s.x]);
      expect(
        [for (final s in shuffled) s.marks.length],
        [for (final s in ordered) s.marks.length],
      );
    });

    testWidgets('a chart with gaps lays out, labels only its stops', (
      tester,
    ) async {
      final touched = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [ChartKitTheme()]),
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: ChartKitLineChart(
                series: [series(_gapped)],
                onTouch: touched.add,
                pointLabel: (i) => 'stop $i',
              ),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('stop')), findsNWidgets(4));
      expect(tester.takeException(), isNull);
      // x runs 0..4 over the 200 px less the dot inset: the last stop is 3.
      await tester.tapAt(
        tester.getTopLeft(find.byType(ChartKitLineChart)) +
            const Offset(100, 50),
      );
      expect(touched, isNotEmpty);
      expect(touched.every((i) => i >= 0 && i < 4), isTrue);
    });
  });

  group('shapes in the painter', () {
    test('a curved series stays inside the range of its points', () {
      final rec = paint([
        series(const [
          ChartKitPoint(0, 0),
          ChartKitPoint(1, 0),
          ChartKitPoint(2, 10),
          ChartKitPoint(3, 10),
          ChartKitPoint(4, 10),
        ], shape: ChartKitLineShape.monotoneCurve),
      ]);
      final b = rec.paths.single.getBounds();
      expect(b.top, 0);
      expect(b.bottom, 100);
    });

    test('a stepped series with a fill closes along the steps', () {
      final rec = paint([
        series(
          const [ChartKitPoint(0, 2), ChartKitPoint(2, 6), ChartKitPoint(4, 4)],
          shape: ChartKitLineShape.stepAfter,
          fill: wash,
        ),
      ]);
      final fill = rec.paths.first;
      expect(fill.contains(const Offset(50, 85)), isTrue);
      expect(fill.contains(const Offset(50, 70)), isFalse); // above the step
      expect(fill.contains(const Offset(150, 50)), isTrue); // the 6 plateau
      expect(fill.contains(const Offset(150, 30)), isFalse);
    });

    test('a dashed curve is one path of dashes along the curve', () {
      final rec = paint([
        series(
          const [
            ChartKitPoint(0, 0),
            ChartKitPoint(2, 10),
            ChartKitPoint(4, 0),
          ],
          shape: ChartKitLineShape.monotoneCurve,
          dash: const [6, 4],
        ),
      ]);
      final path = rec.paths.single;
      expect(path.computeMetrics().length, greaterThan(10));
    });

    test('dots stay on the readings, not on the curve samples', () {
      final rec = paint([
        series(
          const [
            ChartKitPoint(0, 0),
            ChartKitPoint(2, 10),
            ChartKitPoint(4, 0),
          ],
          shape: ChartKitLineShape.monotoneCurve,
          dotRadius: 3,
        ),
      ]);
      final raw = rec.calls.firstWhere(
        (c) => c.$1 == 'Symbol("drawRawPoints")',
      );
      expect((raw.$2[1] as Float32List), hasLength(6));
    });
  });

  group('gradients and areas', () {
    test('a gradient on the stroke sets the shader; none leaves it unset', () {
      final withGradient = paint([series(_gapped, gradient: wash)]);
      expect(withGradient.paints.single.shader, isNotNull);
      expect(paint([series(_gapped)]).paints.single.shader, isNull);
    });

    test('the area above the line reaches the top of the plot', () {
      final rec = paint([
        series(const [
          ChartKitPoint(0, 2),
          ChartKitPoint(4, 2),
        ], aboveFill: wash),
      ]);
      final above = rec.paths.first;
      expect(above.contains(const Offset(100, 10)), isTrue);
      expect(above.contains(const Offset(100, 90)), isFalse);
      expect(rec.paints.first.shader, isNotNull);
    });

    test('the area between two series is drawn behind both, per run', () {
      final top = series(_gapped);
      final bottom = series(const [
        ChartKitPoint(0, 0),
        ChartKitPoint(1, 1),
        ChartKitPoint(2, 1),
        ChartKitPoint(3, 1),
        ChartKitPoint(4, 2),
      ]);
      final rec = paint(
        [top, bottom],
        const [
          ChartKitBetweenArea(
            fromSeries: 0,
            toSeries: 1,
            color: Color(0x33FF0000),
          ),
        ],
      );
      final first = rec.calls.first;
      expect(first.$1, 'Symbol("drawPath")'); // before any line
      final area = rec.paths.first;
      expect(area.computeMetrics().toList(), hasLength(2));
      expect(area.contains(const Offset(25, 60)), isTrue); // between 0..1
      expect(area.contains(const Offset(175, 60)), isTrue); // between 3..4
      expect(area.contains(const Offset(100, 60)), isFalse); // the gap
      expect(area.contains(const Offset(25, 5)), isFalse); // above the top line
    });

    test('a between gradient wins over its colour; a bad index is ignored', () {
      final s = series(_gapped);
      final rec = paint(
        [s, s],
        const [
          ChartKitBetweenArea(
            fromSeries: 0,
            toSeries: 1,
            color: Color(0xFF00FF00),
            gradient: wash,
          ),
          ChartKitBetweenArea(
            fromSeries: 0,
            toSeries: 9,
            color: Color(0xFF0000FF),
          ),
        ],
      );
      expect(rec.paints.first.shader, isNotNull);
      expect(
        rec.calls.where((c) => c.$1 == 'Symbol("drawPath")').length,
        3, // one area, two lines' strokes
      );
    });

    test('betweenAreas are part of what repaints', () {
      final a = ChartKitLinePainter(series: [series(_gapped)], layout: layout);
      final b = ChartKitLinePainter(
        series: [series(_gapped)],
        layout: layout,
        betweenAreas: const [ChartKitBetweenArea(fromSeries: 0, toSeries: 0)],
      );
      expect(a.shouldRepaint(a), isFalse);
      expect(a.shouldRepaint(b), isTrue);
    });
  });
}
