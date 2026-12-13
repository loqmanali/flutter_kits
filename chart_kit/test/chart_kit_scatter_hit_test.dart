import 'dart:math' as math;

import 'package:chart_kit/src/chart_kit_axes.dart';
import 'package:chart_kit/src/chart_kit_plot_layout.dart';
import 'package:chart_kit/src/chart_kit_scatter_model.dart';
import 'package:chart_kit/src/chart_kit_scatter_series.dart';
import 'package:chart_kit/src/chart_kit_scatter_shape.dart';
import 'package:chart_kit/src/chart_kit_axis_titles.dart';
import 'package:chart_kit/src/chart_kit_point.dart';
import 'package:chart_kit/src/chart_kit_scatter_chart.dart';
import 'package:chart_kit/src/chart_kit_scatter_painter.dart';
import 'package:chart_kit/src/chart_kit_touch_layer.dart';
import 'package:chart_kit/src/chart_kit_touch.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFCC2222);

ChartKitPlotLayout _layout({double inset = 0}) => ChartKitPlotLayout(
  size: const Size(200, 100),
  axes: const ChartKitAxes(),
  minX: 0,
  maxX: 10,
  minY: 0,
  maxY: 10,
  inset: inset,
);

ChartKitScatterSeries _series(List<(double, double)> p, {double radius = 4}) =>
    ChartKitScatterSeries(
      points: [for (final (x, y) in p) ChartKitScatterPoint(x, y)],
      color: _red,
      radius: radius,
    );

void main() {
  group('shapes', () {
    test('vertices stand where the half-extent says', () {
      const c = Offset(10, 20);
      expect(ChartKitScatterShape.circle.vertices(c, 4), isEmpty);
      expect(ChartKitScatterShape.square.vertices(c, 4), const [
        Offset(6, 16),
        Offset(14, 16),
        Offset(14, 24),
        Offset(6, 24),
      ]);
      expect(ChartKitScatterShape.diamond.vertices(c, 4), const [
        Offset(10, 16),
        Offset(14, 20),
        Offset(10, 24),
        Offset(6, 20),
      ]);
      final t = ChartKitScatterShape.triangle.vertices(c, 4);
      expect(t[0], const Offset(10, 16));
      expect(t[1].dx, closeTo(10 + 4 * math.sqrt(3) / 2, 1e-9));
      expect(t[1].dy, closeTo(22, 1e-9));
      expect(t[2].dx, closeTo(10 - 4 * math.sqrt(3) / 2, 1e-9));
      expect(t[2].dy, closeTo(22, 1e-9));
    });
  });

  group('hit test', () {
    ChartKitScatterModel model(List<(double, double)> p, {double r = 4}) =>
        ChartKitScatterModel([_series(p, radius: r)]);

    test('picks the nearest point in 2D, not the nearest by x', () {
      // px: A (100,50), B (101,90): B is nearer in x to a touch at x=101.
      final m = model([(5, 5), (5.05, 1)]);
      final index = m.indexFor(_layout(), 24);
      expect(index.nearest(101, 52), 0);
      expect(index.nearest(101, 88), 1);
    });

    test('overlapping points: the nearest centre, then the later one', () {
      final m = model([(5, 5), (5.1, 5), (5, 5)]);
      final index = m.indexFor(_layout(), 24);
      expect(index.nearest(102, 50), 1);
      expect(index.nearest(100, 50), 2);
    });

    test('unsorted input answers by its own indices', () {
      final m = model([(9, 9), (1, 1), (5, 5)]);
      final index = m.indexFor(_layout(), 24);
      expect(index.nearest(20, 90), 1);
      expect(index.nearest(180, 10), 0);
      expect(index.nearest(100, 50), 2);
    });

    test('null outside every reach, null with no points', () {
      final m = model([(5, 5)]);
      final index = m.indexFor(_layout(), 24);
      expect(index.nearest(100 + 24, 50), isNotNull);
      expect(index.nearest(100 + 24.5, 50), isNull);
      expect(index.nearest(0, 0), isNull);
      expect(index.nearest(-500, 900), isNull);
      expect(model([]).indexFor(_layout(), 24).nearest(1, 1), isNull);
    });

    test('a bubble is hit by its own radius when larger than the finger', () {
      final m = model([(5, 5)], r: 40);
      expect(m.indexFor(_layout(), 24).nearest(100, 50 + 39), 0);
      expect(m.indexFor(_layout(), 24).nearest(100, 50 + 41), isNull);
    });

    test('the index is rebuilt only when the geometry changes', () {
      final m = model([(5, 5)]);
      final a = m.indexFor(_layout(), 24);
      expect(identical(m.indexFor(_layout(), 24), a), isTrue);
      expect(identical(m.indexFor(_layout(inset: 4), 24), a), isFalse);
    });

    test('agrees with brute force: 2000 points x 200 queries', () {
      final rnd = math.Random(7);
      final points = ChartKitScatterSeries(
        color: _red,
        points: [
          for (var i = 0; i < 2000; i++)
            ChartKitScatterPoint(
              rnd.nextDouble() * 10,
              rnd.nextDouble() * 10,
              radius: rnd.nextBool() ? 2 + rnd.nextDouble() * 20 : null,
            ),
        ],
      );
      final m = ChartKitScatterModel([points]);
      final index = m.indexFor(_layout(), 12);
      var hits = 0;
      for (var q = 0; q < 200; q++) {
        final x = rnd.nextDouble() * 260 - 30;
        final y = rnd.nextDouble() * 140 - 20;
        final got = index.nearest(x, y);
        expect(got, index.nearestBrute(x, y), reason: 'query $q ($x, $y)');
        if (got != null) hits++;
      }
      expect(hits, greaterThan(20));
    });
  });

  testWidgets('overlays share the plot layout with axes, titles and RTL', (
    tester,
  ) async {
    final controller = ChartKitSelectionController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                height: 240,
                child: ChartKitScatterChart(
                  series: [
                    _series([(1, 1), (9, 9), (5, 5)]),
                  ],
                  minX: 0,
                  maxX: 10,
                  minY: 0,
                  maxY: 10,
                  selectionController: controller,
                  axes: const ChartKitAxes(
                    yLabelWidth: 40,
                    xLabelHeight: 20,
                    yLabelsSide: ChartKitAxisSide.end,
                    titles: ChartKitAxisTitles(
                      yStart: ChartKitAxisTitle(child: SizedBox(), extent: 18),
                      x: ChartKitAxisTitle(child: SizedBox(), extent: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final painter = tester
        .widget<CustomPaint>(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is ChartKitScatterPainter,
          ),
        )
        .painter!;
    final plot = (painter as ChartKitScatterPainter).layout;
    final touch = tester.widget<ChartKitTouchLayer>(
      find.byType(ChartKitTouchLayer),
    );
    expect(touch.layout.sameGeometry(plot), isTrue);
    expect(plot.plot.width, lessThan(360 - 40));
    final origin = tester.getTopLeft(find.byType(ChartKitScatterChart));
    await tester.tapAt(origin + plot.offsetOf(const ChartKitPoint(9, 9)));
    expect(controller.value, 1);
  });
}
