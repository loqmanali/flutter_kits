import 'dart:math' as math;

import 'package:chart_kit/src/chart_kit_radar_chart.dart';
import 'package:chart_kit/src/chart_kit_radar_data_set.dart';
import 'package:chart_kit/src/chart_kit_radar_geometry.dart';
import 'package:chart_kit/src/chart_kit_radar_painter.dart';
import 'package:chart_kit/src/chart_kit_radar_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _red = Color(0xFFCC0000);
const _blue = Color(0xFF0000CC);

ChartKitRadarGeometry _geometry({
  List<String>? titles,
  List<ChartKitRadarDataSet>? dataSets,
  Size size = const Size(360, 360),
  ChartKitRadarGridShape shape = ChartKitRadarGridShape.polygon,
  int ticks = 4,
  double fontSize = 12,
}) => ChartKitRadarGeometry(
  size: size,
  titles: titles ?? ['A', 'B', 'C', 'D'],
  dataSets:
      dataSets ??
      const [
        ChartKitRadarDataSet(values: [10, 5, 10, 0], color: _red),
        ChartKitRadarDataSet(values: [2, 8, 4, 6], color: _blue),
      ],
  min: 0,
  max: 10,
  ticks: ticks,
  gridShape: shape,
  startAngle: -math.pi / 2,
  clockwise: true,
  style: const ChartKitRadarStyle(),
  titleStyle: TextStyle(fontSize: fontSize),
);

void main() {
  test('vertices sit at value/max of the radius on their axis', () {
    final g = _geometry();
    final c = g.center;
    final r = g.radius;
    expect(r, greaterThan(50));
    // axis 0 points up, then clockwise: right, down, left.
    final a = g.vertices[0];
    expect((a[0] - (c + Offset(0, -r))).distance, lessThan(1e-9));
    expect((a[1] - (c + Offset(r * .5, 0))).distance, lessThan(1e-9));
    expect((a[2] - (c + Offset(0, r))).distance, lessThan(1e-9));
    expect(a[3], c); // value 0 is the centre
    final b = g.vertices[1];
    expect((b[0] - (c + Offset(0, -r * .2))).distance, lessThan(1e-9));
    expect((b[3] - (c + Offset(-r * .6, 0))).distance, lessThan(1e-9));
  });

  test('values outside min..max and missing ones are held to the ends', () {
    final g = _geometry(
      dataSets: const [
        ChartKitRadarDataSet(values: [99, -4, double.nan], color: _red),
      ],
    );
    final v = g.vertices.single;
    expect((v[0] - g.center).distance, closeTo(g.radius, 1e-9));
    expect(v[1], g.center);
    expect(v[2], g.center);
    expect(v[3], g.center); // missing
  });

  test('grid rings are concentric polygons or circles', () {
    final poly = _geometry(ticks: 3);
    final r = poly.radius;
    final bounds = poly.rings.getBounds();
    expect(bounds.top, closeTo(poly.center.dy - r, 1e-6));
    expect(bounds.right, closeTo(poly.center.dx + r, 1e-6));
    // a point on the second ring's top vertex lies on the path's outline only
    // for the polygon; a circle of the same radius contains the diagonal.
    final diagonal = poly.center + Offset(r, r) * (math.sqrt1_2 * .99);
    expect(poly.rings.contains(diagonal), false); // outside a square-ish web
    final circle = _geometry(ticks: 3, shape: ChartKitRadarGridShape.circle);
    expect(circle.rings.getBounds().width, closeTo(2 * r, 1e-6));
  });

  test('eight axes at 360 dp: titles stay inside and do not overlap', () {
    const names = [
      'Response time',
      'Customer rating',
      'Revenue',
      'Coverage',
      'Retention',
      'Delivery accuracy',
      'Cost',
      'Speed',
    ];
    final g = _geometry(
      titles: names,
      size: const Size(360, 360),
      // The test font draws every glyph a full em wide; 7 stands in for a
      // real 12 pt face.
      fontSize: 7,
      dataSets: [ChartKitRadarDataSet(values: List.filled(8, 5), color: _red)],
    );
    final box = Offset.zero & g.size;
    expect(g.titleBoxes, hasLength(8));
    expect(g.radius, greaterThan(40));
    for (final a in g.titleBoxes) {
      expect(box.contains(a.rect.topLeft), true, reason: '${a.text} ${a.rect}');
      expect(
        box.contains(a.rect.bottomRight),
        true,
        reason: '${a.text} ${a.rect}',
      );
      for (final b in g.titleBoxes) {
        if (a.text.compareTo(b.text) < 0) {
          expect(a.rect.overlaps(b.rect), false, reason: '${a.text}/${b.text}');
        }
      }
    }
  });

  test('hit test: a corner, then a polygon, then nothing', () {
    final g = _geometry();
    final tip = g.vertices[0][0];
    expect(
      g.hitTest(tip + const Offset(3, 3)),
      const ChartKitRadarSelection(0, 0),
    );
    // Inside the red polygon only, away from every corner.
    expect(
      g.hitTest(g.center + Offset(g.radius * .2, -g.radius * .1)),
      isNotNull,
    );
    final inside = g.hitTest(g.center + Offset(g.radius * .2, -g.radius * .1));
    expect(inside!.vertex, isNull);
    expect(g.hitTest(Offset.zero), isNull);
    // The blue set is drawn last, so it wins where both hold the point.
    expect(g.hitTest(g.center + Offset(g.radius * .3, 0))!.dataSet, 1);
  });

  test('fewer than three axes draws nothing; equal inputs are equal', () {
    final two = ChartKitRadarGeometry(
      size: const Size(100, 100),
      titles: const ['A', 'B'],
      dataSets: const [],
      min: 0,
      max: 1,
      ticks: 2,
      gridShape: ChartKitRadarGridShape.circle,
      startAngle: 0,
      clockwise: true,
      style: const ChartKitRadarStyle(),
      titleStyle: const TextStyle(),
    );
    expect(() => two.vertices, throwsAssertionError);
    expect(_geometry(), _geometry());
    expect(
      _geometry() ==
          _geometry(
            dataSets: const [
              ChartKitRadarDataSet(values: [1, 2, 3, 4], color: _red),
            ],
          ),
      false,
    );
  });

  Widget host(Widget chart) => MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 320, height: 320, child: chart),
      ),
    ),
  );

  testWidgets('semantics: one node per data set; tap selects it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final selection = ValueNotifier<ChartKitRadarSelection?>(null);
    await tester.pumpWidget(
      host(
        ChartKitRadarChart(
          titles: const ['A', 'B', 'C', 'D'],
          dataSets: const [
            ChartKitRadarDataSet(
              values: [10, 5, 10, 1],
              color: _red,
              semanticsLabel: 'Red set',
            ),
            ChartKitRadarDataSet(
              values: [2, 8, 4, 6],
              color: _blue,
              semanticsLabel: 'Blue set',
            ),
          ],
          selection: selection,
        ),
      ),
    );
    expect(find.semantics.byLabel('Red set'), findsOneWidget);
    expect(find.semantics.byLabel('Blue set'), findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel('Blue set'));
    await tester.pump();
    expect(selection.value, const ChartKitRadarSelection(1));
    handle.dispose();
  });

  testWidgets('a touch selects without repainting the static layer', (
    tester,
  ) async {
    final selection = ValueNotifier<ChartKitRadarSelection?>(null);
    await tester.pumpWidget(
      host(
        ChartKitRadarChart(
          titles: const ['A', 'B', 'C', 'D'],
          dataSets: const [
            ChartKitRadarDataSet(values: [10, 5, 10, 1], color: _red),
          ],
          selection: selection,
        ),
      ),
    );
    final base = ChartKitRadarPainter.paintCount;
    expect(base, greaterThan(0));
    final origin = tester.getTopLeft(find.byType(ChartKitRadarChart));
    // Just above the centre: inside the polygon, near no corner but the
    // fourth, which is at the centre-left; stay clear of it.
    await tester.tapAt(origin + const Offset(160, 160 - 60));
    await tester.pump();
    expect(selection.value, isNotNull);
    expect(ChartKitRadarPainter.paintCount, base);
    await tester.tapAt(origin + const Offset(2, 2));
    await tester.pump();
    expect(selection.value, isNull);
    expect(ChartKitRadarPainter.paintCount, base);
  });
}
