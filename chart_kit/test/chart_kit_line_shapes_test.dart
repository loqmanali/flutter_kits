import 'dart:math' as math;

import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_dash.dart';
import 'package:chart_kit/src/chart_kit_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

List<Offset> pts(List<(double, double)> p) => [
  for (final (x, y) in p) Offset(x, y),
];

double lengthOf(List<Offset> l) {
  var t = 0.0;
  for (var i = 1; i < l.length; i++) {
    t += (l[i] - l[i - 1]).distance;
  }
  return t;
}

void main() {
  group('step shapes', () {
    final p = pts([(0, 10), (10, 30), (20, 20)]);

    test('stepAfter holds each value until the next x', () {
      expect(
        chartKitShaped(ChartKitLineShape.stepAfter, p),
        pts([(0, 10), (10, 10), (10, 30), (20, 30), (20, 20)]),
      );
    });

    test('stepBefore moves at the earlier x', () {
      expect(
        chartKitShaped(ChartKitLineShape.stepBefore, p),
        pts([(0, 10), (0, 30), (10, 30), (10, 20), (20, 20)]),
      );
    });

    test('stepMiddle moves halfway', () {
      expect(
        chartKitShaped(ChartKitLineShape.stepMiddle, p),
        pts([
          (0, 10),
          (5, 10),
          (5, 30),
          (10, 30),
          (15, 30),
          (15, 20),
          (20, 20),
        ]),
      );
    });

    test('straight is the list itself; one point is left alone', () {
      expect(
        identical(chartKitShaped(ChartKitLineShape.straight, p), p),
        isTrue,
      );
      final one = pts([(1, 2)]);
      expect(chartKitShaped(ChartKitLineShape.stepAfter, one), one);
    });
  });

  group('monotone curve', () {
    test('passes through every point exactly', () {
      final rnd = math.Random(7);
      final p = pts([
        for (var i = 0; i < 40; i++)
          (i * 37.0 + rnd.nextDouble() * 5, rnd.nextDouble() * 100),
      ]);
      final out = chartKitShaped(ChartKitLineShape.monotoneCurve, p, step: 1);
      final set = out.toSet();
      expect(p.every(set.contains), isTrue);
      expect(out.first, p.first);
      expect(out.last, p.last);
      for (var i = 1; i < out.length; i++) {
        expect(out[i].dx, greaterThan(out[i - 1].dx));
      }
    });

    test('never leaves the range of the two points a sample sits between', () {
      final rnd = math.Random(11);
      for (var round = 0; round < 25; round++) {
        final p = pts([
          for (var i = 0; i < 12; i++)
            (
              i * 120.0 + rnd.nextDouble() * 20,
              // plateaus, spikes and steps: where a spline overshoots
              [0.0, 0.0, 100.0, 100.0, rnd.nextDouble() * 100, 50.0][rnd
                  .nextInt(6)],
            ),
        ]);
        final out = chartKitShaped(ChartKitLineShape.monotoneCurve, p, step: 1);
        var segment = 0;
        var perSegment = 0;
        for (final o in out) {
          while (segment < p.length - 2 && o.dx > p[segment + 1].dx) {
            expect(perSegment, greaterThanOrEqualTo(50)); // samples a segment
            segment++;
            perSegment = 0;
          }
          perSegment++;
          final lo = math.min(p[segment].dy, p[segment + 1].dy);
          final hi = math.max(p[segment].dy, p[segment + 1].dy);
          expect(o.dy, inInclusiveRange(lo, hi));
        }
      }
    });

    test('is monotone inside a monotone stretch', () {
      final p = pts([(0, 0), (50, 10), (100, 80), (150, 90), (200, 200)]);
      final out = chartKitShaped(ChartKitLineShape.monotoneCurve, p, step: 1);
      for (var i = 1; i < out.length; i++) {
        expect(out[i].dy, greaterThanOrEqualTo(out[i - 1].dy));
      }
    });

    test('two points are a straight line; a repeated x is left alone', () {
      final two = pts([(0, 0), (100, 50)]);
      final line = chartKitShaped(
        ChartKitLineShape.monotoneCurve,
        two,
        step: 1,
      );
      for (final o in line) {
        expect(o.dy, closeTo(o.dx / 2, 1e-9));
      }
      final repeated = pts([(0, 0), (10, 5), (10, 9), (20, 1)]);
      expect(
        chartKitShaped(ChartKitLineShape.monotoneCurve, repeated),
        repeated,
      );
    });

    test('a dense series costs one vertex a point', () {
      final p = pts([
        for (var i = 0; i < 10000; i++) (i * .03, math.sin(i / 700) * 50),
      ]);
      expect(
        chartKitShaped(ChartKitLineShape.monotoneCurve, p).length,
        p.length,
      );
    });

    test('dashes follow the curve, not its chord', () {
      final p = pts([(0, 0), (100, 80), (200, 0)]);
      final curve = chartKitShaped(ChartKitLineShape.monotoneCurve, p, step: 1);
      expect(lengthOf(curve), greaterThan(lengthOf(p) - 1));
      final dashed = chartKitDashed(curve, [6, 4]);
      final drawn = dashed.computeMetrics().fold(0.0, (a, m) => a + m.length);
      expect(drawn, closeTo(lengthOf(curve) * .6, 4));
      expect(
        dashed.getBounds().bottom,
        closeTo(curve.map((o) => o.dy).reduce(math.max), 1),
      );
    });
  });

  group('runs', () {
    test('without a gap the same list comes back', () {
      final p = pts([(0, 1), (1, 2)]);
      final runs = chartKitRuns(p);
      expect(runs, hasLength(1));
      expect(identical(runs.first, p), isTrue);
      expect(chartKitRuns(const []), isEmpty);
    });

    test('NaN and infinity end a run and are dropped', () {
      final runs = chartKitRuns([
        const Offset(0, 1),
        const Offset(1, 2),
        const Offset(2, double.nan),
        const Offset(3, 3),
        const Offset(4, double.infinity),
        const Offset(double.negativeInfinity, 1),
        const Offset(5, 4),
        const Offset(6, 5),
      ]);
      expect(runs, [
        pts([(0, 1), (1, 2)]),
        pts([(3, 3)]),
        pts([(5, 4), (6, 5)]),
      ]);
    });

    test('clipping a polyline to an x span interpolates the ends', () {
      final l = pts([(0, 0), (10, 10), (20, 0)]);
      expect(chartKitClipX(l, 5, 15), pts([(5, 5), (10, 10), (15, 5)]));
      expect(chartKitClipX(l, 2, 8), pts([(2, 2), (8, 8)]));
      expect(chartKitClipX(l, 0, 20), l);
    });
  });
}
