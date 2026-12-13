import 'dart:ui' show PictureRecorder;

import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const size = Size(100, 50);

  ChartKitLinePainter painter(
    List<(double, double)> p, {
    double minX = 0,
    double maxX = 2,
    double minY = 10,
    double maxY = 30,
    double inset = 0,
  }) => ChartKitLinePainter(
    series: [line(p)],
    layout: layoutOf(
      size,
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      inset: inset,
    ),
  );

  test('maps first to left, last to right, max to top, min to bottom', () {
    final o = painter([(0, 10), (1, 30), (2, 20)]).offsetsFor(0);
    expect(o.first, const Offset(0, 50));
    expect(o[1], const Offset(50, 0));
    expect(o.last, const Offset(100, 25));
  });

  test('the plot is inset so a stroke on the edge is not cut', () {
    final o = painter([(0, 10), (2, 30)], inset: 1).offsetsFor(0);
    expect(o.first, const Offset(1, 49));
    expect(o.last, const Offset(99, 1));
  });

  test('a span of zero centres; empty paints nothing', () {
    final one = painter([(3, 7)], minX: 3, maxX: 3, minY: 7, maxY: 7);
    expect(one.offsetsFor(0).single, const Offset(50, 25));
    final rec = PictureRecorder();
    final canvas = Canvas(rec);
    for (final s in [
      <(double, double)>[],
      [(3.0, 7.0)],
      [(0.0, 5.0), (1.0, 5.0)],
    ]) {
      painter(s).paint(canvas, size);
    }
  });

  test('dots, area and a zero-width line paint without throwing', () {
    final rec = PictureRecorder();
    ChartKitLinePainter(
      series: [
        const ChartKitLineSeries(
          points: [ChartKitPoint(0, 1), ChartKitPoint(1, 2)],
          color: Color(0xFF000000),
          strokeWidth: 0,
          dotRadius: 3,
          dotColor: Color(0xFF000000),
          dotStrokeWidth: 1,
          dotStrokeColor: Color(0xFFFFFFFF),
          fill: LinearGradient(colors: [Color(0xFF000000), Color(0x00000000)]),
        ),
      ],
      layout: layoutOf(size, maxX: 1, maxY: 2),
    ).paint(Canvas(rec), size);
  });

  test('series reach is the larger of half the stroke and the dot ring', () {
    expect(line([(0, 0)], strokeWidth: 2.5).reach, 1.25);
    expect(line([(0, 0)], strokeWidth: 2.5, dotRadius: 3.5).reach, 3.5);
    expect(line([(0, 0)], strokeWidth: 0).reach, 0);
  });

  test('shouldRepaint compares data and geometry', () {
    ChartKitLinePainter of(double y, {double maxX = 1}) => ChartKitLinePainter(
      series: [
        line([(0, 1), (1, y)]),
      ],
      layout: layoutOf(size, maxX: maxX, maxY: 3),
    );
    expect(of(2).shouldRepaint(of(2)), isFalse);
    expect(of(2).shouldRepaint(of(3)), isTrue);
    expect(of(2).shouldRepaint(of(2, maxX: 2)), isTrue);
  });

  testWidgets('stays left to right under an RTL ambient direction', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 100,
            height: 50,
            child: ChartKitLineChart(
              series: [
                line([(0, 1), (1, 2)]),
              ],
            ),
          ),
        ),
      ),
    );
    final paint = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ChartKitLinePainter,
    );
    expect(Directionality.of(t.element(paint)), TextDirection.ltr);
    final p = t.widget<CustomPaint>(paint).painter! as ChartKitLinePainter;
    final o = p.offsetsFor(0);
    expect(o.first.dx, lessThan(o.last.dx));
    expect(t.takeException(), isNull);
  });
}
