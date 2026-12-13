import 'dart:math' as math;

import 'package:chart_kit/src/chart_kit_pie_chart.dart';
import 'package:chart_kit/src/chart_kit_pie_geometry.dart';
import 'package:chart_kit/src/chart_kit_pie_painter.dart';
import 'package:chart_kit/src/chart_kit_pie_section.dart';
import 'package:chart_kit/src/chart_kit_pie_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _tau = math.pi * 2;

List<ChartKitPieSection> _sections(
  List<double> values, {
  bool labels = false,
}) => [
  for (var i = 0; i < values.length; i++)
    ChartKitPieSection(
      value: values[i],
      color: Color(0xFF000000 + 0x2030 * (i + 1)),
      label: labels ? 'Section number ${i + 1}' : null,
      semanticsLabel: 'S${i + 1}',
    ),
];

ChartKitPieGeometry _geometry(
  List<ChartKitPieSection> sections, {
  Size size = const Size(360, 360),
  double hole = 0,
  ChartKitPieStyle style = const ChartKitPieStyle(),
  ChartKitPieLabelPlacement placement = ChartKitPieLabelPlacement.none,
  bool clockwise = true,
}) => ChartKitPieGeometry(
  size: size,
  sections: sections,
  holeRadiusFraction: hole,
  startAngle: -math.pi / 2,
  clockwise: clockwise,
  style: style,
  placement: placement,
  labelStyle: const TextStyle(fontSize: 12),
  inkA: const Color(0xFF000000),
  inkB: const Color(0xFFFFFFFF),
);

Offset _at(ChartKitPieGeometry g, double angle, double radius) =>
    g.center + Offset(math.cos(angle), math.sin(angle)) * radius;

void main() {
  test('sweeps are proportional to values and add up to a turn', () {
    final g = _geometry(_sections([1, 2, 3, 4]));
    expect(g.arcs.map((a) => a.sweep / _tau), [
      closeTo(.1, 1e-12),
      closeTo(.2, 1e-12),
      closeTo(.3, 1e-12),
      closeTo(.4, 1e-12),
    ]);
    expect(g.arcs.fold(0.0, (s, a) => s + a.sweep), closeTo(_tau, 1e-12));
    expect(g.arcs.first.start, -math.pi / 2);
    expect(g.arcs[1].start, closeTo(-math.pi / 2 + .1 * _tau, 1e-12));
  });

  test('counter-clockwise runs the other way', () {
    final g = _geometry(_sections([1, 1]), clockwise: false);
    expect(g.arcs[1].start, closeTo(-math.pi / 2 - math.pi, 1e-12));
  });

  test('the gap is the same width at every radius, in pixels', () {
    for (final hole in [0.0, .5]) {
      final g = _geometry(_sections([1, 1, 1, 1]), hole: hole);
      final boundary = g.arcs[1].start;
      for (final f in [.6, .9]) {
        final r = g.outerRadius * f;
        Offset edge(int arc, double inside) {
          var lo = inside; // inside the section
          var hi = boundary; // in the gap
          for (var i = 0; i < 50; i++) {
            final mid = (lo + hi) / 2;
            if (g.paths[arc].contains(_at(g, mid, r))) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          return _at(g, lo, r);
        }

        final a = edge(0, boundary - .3);
        final b = edge(1, boundary + .3);
        expect((a - b).distance, closeTo(2, .05), reason: 'hole $hole r $r');
      }
    }
  });

  test('a donut has its hole; a click in it picks nothing', () {
    final g = _geometry(_sections([1, 1, 1]), hole: .5);
    expect(g.innerRadius, closeTo(g.outerRadius / 2, 1e-9));
    expect(g.hitTest(g.center), isNull);
    expect(g.hitTest(_at(g, 0, g.innerRadius - 2)), isNull);
    expect(g.hitTest(_at(g, 0, g.innerRadius + 2)), isNotNull);
    expect(
      g.paths[0].contains(_at(g, g.arcs[0].mid, g.innerRadius - 2)),
      false,
    );
    expect(g.paths[0].contains(_at(g, g.arcs[0].mid, g.innerRadius + 4)), true);
  });

  test('hit test picks the section at its middle and across a boundary', () {
    final g = _geometry(_sections([1, 2, 3, 4]));
    for (final a in g.arcs) {
      expect(g.hitTest(_at(g, a.mid, g.outerRadius * .7)), a.index);
    }
    final edge = g.arcs[1].end;
    expect(g.hitTest(_at(g, edge - .02, g.outerRadius * .8)), 1);
    expect(g.hitTest(_at(g, edge + .02, g.outerRadius * .8)), 2);
    expect(g.hitTest(_at(g, 0, g.outerRadius + 3)), isNull);
  });

  test('the selected section is raised by the style value', () {
    const grow = 6.0;
    final g = _geometry(_sections([1, 1, 1, 1]));
    final arc = g.arcs[1];
    final at = _at(g, arc.mid, g.outerRadius + grow / 2);
    expect(g.pathOf(arc).contains(at), false);
    expect(g.pathOf(arc, grow: grow).contains(at), true);
    expect(g.hitTest(at), isNull);
    expect(g.hitTest(at, selected: 1), 1);
    expect(g.hitTest(at, selected: 2), isNull);
    expect(
      g.pathOf(arc, grow: grow).getBounds().width,
      greaterThan(g.pathOf(arc).getBounds().width),
    );
  });

  test(
    'outside labels: eight small sections, none overlap or leave 360 dp',
    () {
      final g = _geometry(
        _sections([30, 1, 1, 1, 1, 1, 1, 1], labels: true),
        size: const Size(360, 300),
        placement: ChartKitPieLabelPlacement.outside,
      );
      final box = Offset.zero & g.size;
      expect(g.labels, hasLength(8));
      for (final a in g.labels) {
        expect(box.contains(a.rect.topLeft), true, reason: '${a.rect}');
        expect(box.contains(a.rect.bottomRight), true, reason: '${a.rect}');
        for (final b in g.labels) {
          if (a.index < b.index) {
            expect(
              a.rect.overlaps(b.rect),
              false,
              reason: '${a.rect} ${b.rect}',
            );
          }
        }
      }
      expect(g.outerRadius, greaterThan(20));
    },
  );

  test('inside labels only where the text fits whole', () {
    final g = _geometry([
      const ChartKitPieSection(
        value: 90,
        color: Color(0xFF123456),
        label: 'Big',
      ),
      const ChartKitPieSection(
        value: 1,
        color: Color(0xFF654321),
        label: 'Tiny section label',
      ),
    ], placement: ChartKitPieLabelPlacement.inside);
    expect(g.labels.map((l) => l.text), ['Big']);
  });

  test('zero is skipped, negative throws, empty draws nothing', () {
    final g = _geometry(_sections([0, 5, 0, 5]));
    expect(g.arcs.map((a) => a.index), [1, 3]);
    expect(g.arcs.first.sweep, closeTo(math.pi, 1e-12));
    expect(() => _geometry(_sections([1, -2])).arcs, throwsArgumentError);
    final empty = _geometry(const []);
    expect(empty.arcs, isEmpty);
    expect(empty.paths, isEmpty);
    expect(empty.hitTest(empty.center), isNull);
    expect(_geometry(_sections([0, 0])).arcs, isEmpty);
  });

  test('a single section is a whole ring with no gap', () {
    final g = _geometry(_sections([7]), hole: .5);
    expect(g.arcs, hasLength(1));
    expect(g.arcs.single.sweep, closeTo(_tau, 1e-12));
    final r = (g.innerRadius + g.outerRadius) / 2;
    for (var k = 0; k < 24; k++) {
      expect(g.paths.single.contains(_at(g, k * _tau / 24, r)), true);
    }
    expect(g.paths.single.contains(g.center), false);
  });

  test('equal inputs are equal geometries; a new value is not', () {
    expect(_geometry(_sections([1, 2])), _geometry(_sections([1, 2])));
    expect(_geometry(_sections([1, 2])) == _geometry(_sections([1, 3])), false);
  });

  Widget host(Widget chart) => MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 300, height: 300, child: chart),
      ),
    ),
  );

  testWidgets('semantics: one node per section, in order, tap selects', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final selection = ValueNotifier<int?>(null);
    final picked = <int?>[];
    await tester.pumpWidget(
      host(
        ChartKitPieChart(
          sections: _sections([1, 0, 2, 3]),
          selection: selection,
          onSelect: picked.add,
        ),
      ),
    );
    for (final label in ['S1', 'S3', 'S4']) {
      expect(find.semantics.byLabel(label), findsOneWidget);
    }
    expect(find.semantics.byLabel('S2'), findsNothing); // zero: no node
    tester.semantics.tap(find.semantics.byLabel('S3'));
    await tester.pump();
    expect(selection.value, 2);
    expect(picked, [2]);
    handle.dispose();
  });

  testWidgets('a touch selects without repainting the static layer', (
    tester,
  ) async {
    final selection = ValueNotifier<int?>(null);
    await tester.pumpWidget(
      host(
        ChartKitPieChart(
          sections: _sections([1, 1, 1, 1]),
          holeRadiusFraction: .5,
          selection: selection,
          centerBuilder: (_) => const Text('Total'),
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(ChartKitPieChart));
    final base = ChartKitPieSectionsPainter.paintCount;
    expect(base, greaterThan(0));
    // 3 o'clock is inside section 0 (first quarter runs 12 to 3 o'clock; use
    // 4 o'clock for section 1).
    await tester.tapAt(origin + const Offset(150 + 100, 150 + 40));
    await tester.pump();
    expect(selection.value, 1);
    expect(ChartKitPieSectionsPainter.paintCount, base);
    await tester.tapAt(
      origin + const Offset(150, 150 + 50),
    ); // the hole, clear of the text
    await tester.pump();
    expect(selection.value, isNull);
    expect(ChartKitPieSectionsPainter.paintCount, base);
  });
}
