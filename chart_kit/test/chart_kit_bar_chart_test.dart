import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  const size = Size(200, 100);
  const black = Color(0xFF000000);

  ChartKitBarPainter painter({
    List<double> values = const [10, 20, 40, 0],
    Color? track,
  }) => ChartKitBarPainter(
    bars: [for (final v in values) ChartKitBar(value: v, color: black)],
    layout: layoutOf(size, minX: -.5, maxX: values.length - .5, maxY: 40),
    barWidth: 10,
    topRadius: 4,
    trackColor: track,
  );

  test('bars stand centred in equal slots, on min y, to their height', () {
    final p = painter();
    final r0 = p.rectFor(0, 10);
    expect(r0.left, 20); // slot 50 wide, centre 25, width 10
    expect(r0.right, 30);
    expect(r0.bottom, 100);
    expect(r0.top, 75); // 10 of 40 on a 100 tall plot
    expect(p.rectFor(2, 40).top, 0);
    expect(p.rectFor(3, 0).height, 0);
    expect(p.rectFor(1, 20).center.dx, 75);
  });

  test('a track stands behind every bar up to max y', () {
    expect(painter(track: black).rectFor(0, 40).top, 0);
  });

  test('shouldRepaint compares bars', () {
    expect(painter().shouldRepaint(painter()), isFalse);
    expect(painter().shouldRepaint(painter(values: [10, 20, 41, 0])), isTrue);
    expect(painter().shouldRepaint(painter(track: black)), isTrue);
  });

  test('grid and axes: rules at y values, plot shrinks by reserved room', () {
    final layout = layoutOf(
      size,
      maxY: 40,
      axes: const ChartKitAxes(
        yValues: [0, 20, 40],
        yLabelWidth: 30,
        xLabelHeight: 20,
      ),
    );
    expect(layout.plot, const Rect.fromLTRB(30, 0, 200, 80));
    expect(layout.yOf(0), 80);
    expect(layout.yOf(20), 40);
    expect(layout.yOf(40), 0);
    final end = layoutOf(
      size,
      axes: const ChartKitAxes(yLabelWidth: 30, yLabelsAtEnd: true),
    );
    expect(end.plot, const Rect.fromLTRB(0, 0, 170, 100));
  });

  test('hit test picks the nearest index by x, null outside the plot', () {
    final layout = layoutOf(
      size,
      minX: -.5,
      maxX: 3.5,
      axes: const ChartKitAxes(yLabelWidth: 40),
    );
    final pts = [for (var i = 0; i < 4; i++) ChartKitPoint(i.toDouble(), 1)];
    // plot 40..200, slot 40 wide: centres 60, 100, 140, 180.
    expect(layout.nearestIndex(pts, 41), 0);
    expect(layout.nearestIndex(pts, 79), 0);
    expect(layout.nearestIndex(pts, 81), 1);
    expect(layout.nearestIndex(pts, 199), 3);
    expect(layout.nearestIndex(pts, 10), isNull);
    expect(layout.nearestIndex(const [], 100), isNull);
  });

  test('tooltip stays inside the box at both edges and above the anchor', () {
    const box = Size(200, 100);
    const child = Size(80, 30);
    Offset at(Offset anchor) => ChartKitTooltipLayout(
      anchor: anchor,
      margin: 12,
    ).getPositionForChild(box, child);
    expect(at(const Offset(100, 80)), const Offset(60, 38));
    expect(at(const Offset(2, 80)).dx, 0);
    expect(at(const Offset(199, 80)).dx, 120);
    expect(at(const Offset(100, 5)).dy, 0);
  });

  Future<void> pump(
    WidgetTester t,
    TextDirection dir, {
    ValueChanged<int>? onTouch,
    double width = 200,
  }) => t.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: dir,
        child: Center(
          child: SizedBox(
            width: width,
            height: 100,
            child: ChartKitBarChart(
              bars: [
                for (final v in [10.0, 20.0, 40.0])
                  ChartKitBar(value: v, color: black),
              ],
              barWidth: 10,
              maxY: 40,
              onTouch: onTouch,
              tooltipBuilder: (context, i) => Text('tip $i'),
              axes: ChartKitAxes(
                yValues: const [0, 40],
                yLabel: (context, v) => Text('y${v.round()}'),
                yLabelWidth: 30,
                xLabelHeight: 20,
                xLabels: [
                  for (var i = 0; i < 3; i++)
                    ChartKitAxisLabel(
                      i.toDouble(),
                      Text('x$i', textDirection: TextDirection.rtl),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('labels sit under bar centres and beside grid lines', (t) async {
    await pump(t, TextDirection.ltr);
    final box = t.getTopLeft(find.byType(ChartKitBarChart));
    // plot x 30..200, three 56.67 wide slots; bar 0 centre = 30 + 28.33.
    final x0 = t.getCenter(find.text('x0'));
    expect(x0.dx - box.dx, closeTo(30 + 170 / 6, .01));
    expect(x0.dy - box.dy, greaterThan(80));
    final y0 = t.getCenter(find.text('y0'));
    final y40 = t.getCenter(find.text('y40'));
    expect(y0.dy - box.dy, closeTo(80, .01));
    expect(y40.dy - box.dy, closeTo(0, .01));
    expect(t.getTopRight(find.text('y0')).dx - box.dx, lessThanOrEqualTo(30));
  });

  testWidgets('a touch reports the nearest bar and shows its tooltip', (
    t,
  ) async {
    final touched = <int>[];
    await pump(t, TextDirection.ltr, onTouch: touched.add);
    final box = t.getTopLeft(find.byType(ChartKitBarChart));
    final g = await t.startGesture(box + const Offset(190, 50));
    await t.pump(const Duration(milliseconds: 150));
    expect(touched, [2]);
    expect(find.text('tip 2'), findsOneWidget);
    final tip = t.getRect(find.text('tip 2'));
    final chart = t.getRect(find.byType(ChartKitBarChart));
    expect(chart.contains(tip.topLeft), isTrue);
    expect(chart.contains(tip.bottomRight), isTrue);
    await g.up();
    await t.pump();
    expect(find.text('tip 2'), findsNothing);
  });

  testWidgets('label glyphs keep the ambient direction under RTL', (t) async {
    await pump(t, TextDirection.rtl);
    final ctx = t.element(find.text('y0'));
    expect(Directionality.of(ctx), TextDirection.rtl);
    final paint = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ChartKitBarPainter,
    );
    expect(Directionality.of(t.element(paint)), TextDirection.ltr);
  });

  testWidgets('a tooltip fits inside a 320 wide chart', (t) async {
    await pump(t, TextDirection.ltr, width: 320);
    final box = t.getTopLeft(find.byType(ChartKitBarChart));
    final g = await t.startGesture(box + const Offset(310, 50));
    await t.pump(const Duration(milliseconds: 150));
    final tip = t.getRect(find.text('tip 2'));
    expect(tip.right, lessThanOrEqualTo(box.dx + 320));
    await g.up();
  });
}
