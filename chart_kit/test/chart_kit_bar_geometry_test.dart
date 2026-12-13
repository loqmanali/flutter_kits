import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';
import 'support_canvas.dart';

void main() {
  const size = Size(200, 100);
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);

  // y: -50 at the bottom, 50 at the top, so value v stands at 50 - v px.
  ChartKitPlotLayout layout({double minX = -.5, double maxX = 3.5}) =>
      layoutOf(size, minX: minX, maxX: maxX, minY: -50, maxY: 50);

  ChartKitBarGeometry geo({
    List<ChartKitBar> bars = const [],
    List<ChartKitBarGroup>? groups,
    List<ChartKitBarStack>? stacks,
    double? baseline,
    double topRadius = 0,
    double bottomRadius = 0,
    double barSpace = 0,
    double? groupSpace,
    double segmentGap = 0,
    double barWidth = 10,
  }) => ChartKitBarGeometry(
    layout: layout(),
    barWidth: barWidth,
    bars: bars,
    groups: groups,
    stacks: stacks,
    baseline: baseline,
    topRadius: topRadius,
    bottomRadius: bottomRadius,
    barSpace: barSpace,
    groupSpace: groupSpace,
    segmentGap: segmentGap,
  );

  group('baseline', () {
    test(
      'default: bars rise from min y and a value at min y draws nothing',
      () {
        final g = geo(
          bars: const [
            ChartKitBar(value: 10, color: red),
            ChartKitBar(value: -50, color: red),
          ],
        );
        expect(g.rods[0].single.rect.bottom, 100);
        expect(g.rods[0].single.rect.top, 40);
        expect(g.rods[1], isEmpty);
      },
    );

    test('bars under an explicit baseline grow down from it', () {
      final g = geo(
        baseline: 0,
        bars: const [
          ChartKitBar(value: 20, color: red),
          ChartKitBar(value: -30, color: red),
          ChartKitBar(value: 0, color: red),
        ],
      );
      final up = g.rods[0].single.rect, down = g.rods[1].single.rect;
      expect((up.top, up.bottom), (30, 50));
      expect((down.top, down.bottom), (50, 80));
      expect(g.rods[2], isEmpty);
    });

    test('the radius rounds the end away from the baseline', () {
      final g = geo(
        baseline: 0,
        topRadius: 4,
        bottomRadius: 1,
        bars: const [
          ChartKitBar(value: 20, color: red),
          ChartKitBar(value: -20, color: red),
        ],
      );
      final up = g.rods[0].single.rect, down = g.rods[1].single.rect;
      expect((up.tlRadiusX, up.blRadiusX), (4, 1));
      expect((down.tlRadiusX, down.blRadiusX), (1, 4));
    });

    test('NaN and infinity draw nothing', () {
      final g = geo(
        baseline: 0,
        bars: const [
          ChartKitBar(value: double.nan, color: red),
          ChartKitBar(value: double.infinity, color: red),
        ],
      );
      expect(g.rods.every((r) => r.isEmpty), isTrue);
    });
  });

  group('groups', () {
    final groups = [
      const ChartKitBarGroup(0, [
        ChartKitBar(value: 10, color: red),
        ChartKitBar(value: 20, color: blue),
        ChartKitBar(value: -10, color: red),
      ]),
      const ChartKitBarGroup(2, [
        ChartKitBar(value: 5, color: red),
        ChartKitBar(value: 0, color: blue),
      ]),
    ];

    test('rods stand side by side, centred on the group x', () {
      final g = geo(groups: groups, baseline: 0, barSpace: 4);
      // x = 0 is the centre of slot 0: 25 px. Width 3*10 + 2*4 = 38.
      expect(g.groupLeft[0], 25 - 19);
      expect(g.groupRight[0], 25 + 19);
      final lefts = [for (final r in g.rods[0]) r.rect.left];
      final rights = [for (final r in g.rods[0]) r.rect.right];
      expect(lefts, [6, 20, 34]);
      expect(rights, [16, 30, 44]);
      expect([for (final r in g.rods[0]) r.item], [0, 1, 2]);
      // x = 2 is slot 2: 125 px; two rods, one at the baseline draws nothing.
      expect(g.rods[1].single.rect.left, 125 - 12);
      expect(g.rods[1].single.item, 0);
    });

    test('groupSpace narrows the rods until the groups are that far apart', () {
      // groups 100 px apart, 3 rods + 2 gaps of 4: (100 - 20 - 8) / 3 = 24
      // is wider than the bar, so the bar width stays.
      expect(geo(groups: groups, barSpace: 4, groupSpace: 20).rodWidth, 10);
      // groupSpace 90: (100 - 90 - 8) / 3 narrows the rod to 1 (the floor).
      expect(geo(groups: groups, barSpace: 4, groupSpace: 90).rodWidth, 1);
      expect(geo(groups: groups, groupSpace: 76).rodWidth, 8);
      expect(geo(groups: groups, barWidth: 40, groupSpace: 40).rodWidth, 20);
    });

    test('hit-test names the rod under x', () {
      final g = geo(groups: groups, baseline: 0, barSpace: 4);
      expect(g.itemAt(0, 10), 0);
      expect(g.itemAt(0, 26), 1);
      expect(g.itemAt(0, 45), 2);
      expect(g.itemAt(0, -5), 0); // clamped
      expect(g.itemAt(0, 190), 2);
      expect(
        ChartKitBarGeometry(
          layout: layout(),
          barWidth: 10,
          groups: const [ChartKitBarGroup(0, [])],
        ).itemAt(0, 25),
        isNull,
      );
    });

    test('a per-bar gradient overrides the colour in the paint', () {
      const gradient = LinearGradient(colors: [red, blue]);
      final p = ChartKitBarPainter(
        bars: const [],
        layout: layout(),
        barWidth: 10,
        groups: const [
          ChartKitBarGroup(0, [
            ChartKitBar(value: 10, color: red, gradient: gradient),
            ChartKitBar(value: 10, color: red),
          ]),
        ],
      );
      final rec = RecordingCanvas();
      p.paint(rec, size);
      expect(rec.paints.where((x) => x.shader != null), hasLength(1));
      expect(rec.paints.where((x) => x.shader == null), hasLength(1));
    });

    test('1000 groups of 3 draw in one path per colour', () {
      final many = [
        for (var i = 0; i < 1000; i++)
          ChartKitBarGroup(i.toDouble(), [
            for (final c in [red, blue, red])
              ChartKitBar(value: i % 40.0 + 1, color: c),
          ]),
      ];
      final count = CountingCanvas();
      ChartKitBarPainter(
        bars: const [],
        layout: layoutOf(size, minX: -.5, maxX: 999.5, minY: -50, maxY: 50),
        barWidth: 0.2,
        groups: many,
        trackColor: const Color(0x11000000),
      ).paint(count, size);
      expect(count.total, 3); // track strips, red, blue
      expect(count.calls['Symbol("drawPath")'], 3);
    });

    test('a group painter keeps its geometry between paints', () {
      final p = ChartKitBarPainter(
        bars: const [],
        layout: layout(),
        barWidth: 10,
        groups: groups,
      );
      expect(identical(p.geometry, p.geometry), isTrue);
      expect(identical(p.geometry.rods, p.geometry.rods), isTrue);
    });
  });

  group('stacks', () {
    ChartKitBarSegment seg(double v, [Color c = red]) =>
        ChartKitBarSegment(v, c);

    test('positive segments pile up, negative down, from the baseline', () {
      final g = geo(
        baseline: 0,
        stacks: [
          ChartKitBarStack(0, [
            seg(10),
            seg(-5),
            seg(20, blue),
            seg(-10, blue),
          ]),
        ],
      );
      final r = g.rods[0];
      // Positives first (10 then 20), then negatives (-5 then -10).
      expect(
        [for (final x in r) (x.rect.top, x.rect.bottom)],
        [(40, 50), (20, 40), (50, 55), (55, 65)],
      );
      expect([for (final x in r) x.item], [0, 2, 1, 3]);
      expect([for (final x in r) x.rect.left], [20, 20, 20, 20]);
    });

    test('a segment gap sits between pieces, not at the baseline', () {
      final g = geo(
        baseline: 0,
        segmentGap: 2,
        stacks: [
          ChartKitBarStack(0, [
            seg(10),
            seg(10, blue),
            seg(-10),
            seg(-10, blue),
          ]),
        ],
      );
      expect(
        [for (final x in g.rods[0]) (x.rect.top, x.rect.bottom)],
        [
          (40, 50),
          (30, 38), // 20 up, its foot 2 px above the first piece's top
          (50, 60),
          (62, 70),
        ],
      );
    });

    test('only the outer ends are rounded', () {
      final g = geo(
        baseline: 0,
        topRadius: 4,
        bottomRadius: 1,
        stacks: [
          ChartKitBarStack(0, [seg(10), seg(10), seg(10), seg(-10), seg(-10)]),
        ],
      );
      final up = g.rods[0]
          .take(3)
          .map((r) => (r.rect.tlRadiusX, r.rect.blRadiusX));
      expect(up, [(0, 1), (0, 0), (4, 0)]);
      final down = g.rods[0]
          .skip(3)
          .map((r) => (r.rect.tlRadiusX, r.rect.blRadiusX));
      expect(down, [(1, 0), (0, 4)]);
    });

    test(
      'a lone segment is rounded at both ends; zero and NaN draw nothing',
      () {
        final g = geo(
          topRadius: 4,
          bottomRadius: 1,
          stacks: [
            ChartKitBarStack(0, [seg(0), seg(double.nan), seg(10)]),
          ],
        );
        final r = g.rods[0].single.rect;
        expect((r.tlRadiusX, r.blRadiusX), (4, 1));
      },
    );

    test('a segment shorter than the gap is skipped', () {
      final g = geo(
        baseline: 0,
        segmentGap: 3,
        stacks: [
          ChartKitBarStack(0, [seg(10), seg(2, blue), seg(10)]),
        ],
      );
      expect(g.rods[0], hasLength(2));
    });
  });

  group('the chart', () {
    testWidgets('touch reports the group as the stop and the rod as item', (
      tester,
    ) async {
      final touches = <ChartKitTouch>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [ChartKitTheme()]),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 100,
                child: ChartKitBarChart(
                  barWidth: 10,
                  minY: -50,
                  maxY: 50,
                  baseline: 0,
                  barSpace: 4,
                  groups: const [
                    ChartKitBarGroup(0, [
                      ChartKitBar(value: 10, color: red),
                      ChartKitBar(value: 20, color: blue),
                      ChartKitBar(value: -10, color: red),
                    ]),
                    ChartKitBarGroup(1, [
                      ChartKitBar(value: 5, color: red),
                      ChartKitBar(value: 6, color: blue),
                    ]),
                  ],
                  onSelectionChanged: touches.add,
                  pointLabel: (i) => 'group $i',
                ),
              ),
            ),
          ),
        ),
      );
      final box = tester.getTopLeft(find.byType(ChartKitBarChart));
      // 2 groups at x 0 and 1 over -.5..1.5: centres at 50 and 150 px.
      await tester.tapAt(box + const Offset(50, 50));
      await tester.pump(const Duration(seconds: 1));
      final down = touches.firstWhere((t) => t.kind == ChartKitTouchKind.down);
      expect((down.index, down.itemIndex), (0, 1));
      await tester.tapAt(box + const Offset(150 + 14, 50));
      await tester.pump(const Duration(seconds: 1));
      final second = touches.lastWhere((t) => t.kind == ChartKitTouchKind.down);
      expect((second.index, second.itemIndex), (1, 1));
      expect(find.bySemanticsLabel('group 1'), findsOneWidget);
    });
  });
}
