import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  group('series under a look', () {
    ChartKitLineSeries at(ChartKitAppearance a, int i) =>
        (i == 0 ? upper : lower).resolved(
          color: blue,
          strokeWidth: 2,
          look: ChartKitLook.defaultsFor(a),
          index: i,
          surface: white,
        );

    test('hairline: solid filled first series, dashed hollow second', () {
      final s = at(ChartKitAppearance.hairline, 0);
      final d = at(ChartKitAppearance.hairline, 1);
      expect(s.dash, isEmpty);
      expect(s.hollow, isFalse);
      expect(s.strokeWidth, 2.5);
      expect(d.dash, [6, 4]);
      expect(d.hollow, isTrue);
      expect(d.strokeWidth, 2);
      expect(d.dotRadius, 5);
      expect(d.dotStrokeWidth, 2);
      expect(d.dotStrokeColor, white);
    });

    test('classic keeps the series own numbers', () {
      final d = at(ChartKitAppearance.classic, 1);
      expect(d.strokeWidth, 3);
      expect(d.dotRadius, 4);
      expect(d.dash, isEmpty);
      expect(d.hollow, isFalse);
    });

    test('stage dashes the second series and keeps its dots filled', () {
      final d = at(ChartKitAppearance.stage, 1);
      expect(d.dash, [6, 4]);
      expect(d.hollow, isFalse);
      expect(d.strokeWidth, 2.5);
    });
  });

  group('tooltip clears the selected marks', () {
    for (final appearance in [
      ChartKitAppearance.classic,
      ChartKitAppearance.hairline,
    ]) {
      for (final width in [360.0, 390.0, 412.0]) {
        testWidgets('${appearance.name} at $width', (t) async {
          await t.pumpWidget(
            host(
              width: width,
              ChartKitLineChart(
                series: [upper, lower],
                appearance: appearance,
                minY: 60,
                maxY: 160,
                minX: 0,
                maxX: 3,
                tooltipBuilder: (context, i) =>
                    SizedBox(width: 110, height: 44, child: Text('tip $i')),
                axes: const ChartKitAxes(xLabelHeight: 40),
              ),
            ),
          );
          final box = t.getTopLeft(find.byType(ChartKitLineChart));
          for (var i = 0; i < 4; i++) {
            final p = linePainter(t);
            final g = await t.startGesture(
              box + Offset(p.offsetsFor(0)[i].dx, 60),
            );
            await t.pump(const Duration(milliseconds: 150));
            final tip = t.getRect(find.byType(ChartKitTooltip)).shift(-box);
            final look = ChartKitLook.defaultsFor(appearance);
            final reach =
                look.selectedDotDiameter / 2 +
                look.selectedRing +
                look.selectedHalo;
            for (final series in [0, 1]) {
              final o = p.offsetsFor(series)[i];
              expect(
                Rect.fromCircle(center: o, radius: reach).overlaps(tip),
                isFalse,
                reason: 'series $series stop $i tip $tip point $o',
              );
            }
            final chart = t.getRect(find.byType(ChartKitLineChart)).shift(-box);
            expect(chart.contains(tip.topLeft), isTrue);
            expect(
              chart.contains(tip.bottomRight - const Offset(.01, .01)),
              isTrue,
            );
            await g.up();
            await t.pump();
          }
        });
      }
    }

    test('layout prefers the free band between marks (hairline)', () {
      const box = Size(300, 200);
      const child = Size(100, 40);
      final at = const ChartKitTooltipLayout(
        anchor: Offset(150, 40),
        margin: 8,
        marks: [Offset(150, 40), Offset(150, 150)],
        markRadius: 10,
        band: true,
      ).getPositionForChild(box, child);
      expect(at.dy, closeTo(95 - 20, .01));
    });

    test('layout flips below when there is no room above', () {
      const box = Size(300, 200);
      const child = Size(100, 40);
      final at = const ChartKitTooltipLayout(
        anchor: Offset(150, 20),
        margin: 8,
        marks: [Offset(150, 20)],
        markRadius: 10,
      ).getPositionForChild(box, child);
      expect(at.dy, 20 + 10 + 8);
    });
  });

  group('touch selects across all series', () {
    testWidgets('index is the stop, not a first-series point', (t) async {
      final touched = <int>[];
      await t.pumpWidget(
        host(
          ChartKitLineChart(
            series: [
              upper,
              pair([(1, 85), (3, 88)], blue),
            ],
            onTouch: touched.add,
            minX: 0,
            maxX: 3,
          ),
        ),
      );
      final box = t.getTopLeft(find.byType(ChartKitLineChart));
      final o = linePainter(t).offsetsFor(0);
      final g = await t.startGesture(box + Offset(o[3].dx - 1, 50));
      await t.pump(const Duration(milliseconds: 150));
      await g.up();
      expect(touched, [3]);
    });
  });

  group('hairline selection', () {
    testWidgets('marker paints the cursor and enlarged marks', (t) async {
      await t.pumpWidget(
        host(
          ChartKitLineChart(
            series: [upper, lower],
            appearance: ChartKitAppearance.hairline,
            onTouch: (_) {},
          ),
        ),
      );
      final box = t.getTopLeft(find.byType(ChartKitLineChart));
      final g = await t.startGesture(box + const Offset(100, 50));
      await t.pump(const Duration(milliseconds: 150));
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ChartKitSelectionPainter,
        ),
        findsOneWidget,
      );
      await g.up();
    });
  });

  group('capsule', () {
    const series = ChartKitRangeSeries(
      points: [
        ChartKitRangePoint(0, 80, 130),
        ChartKitRangePoint(1, 90, 140),
        ChartKitRangePoint(2, 78, 120),
      ],
      color: blue,
      mutedColor: Color(0xFF7C8FC8),
    );

    testWidgets('x, top and bottom per point; latest in full colour', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          ChartKitRangeChart(
            series: series,
            minY: 60,
            maxY: 160,
            minX: -.5,
            maxX: 2.5,
            valueLabel: (c, v) => Text('${v.round()}'),
          ),
        ),
      );
      final p =
          t
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint && w.painter is ChartKitRangePainter,
                    ),
                  )
                  .painter!
              as ChartKitRangePainter;
      final l = p.layout;
      for (var i = 0; i < 3; i++) {
        final r = p.rectFor(i);
        final pt = series.points[i];
        expect(r.width, 12);
        expect(r.center.dx, closeTo(l.xOf(pt.x), .001));
        expect(r.top, closeTo(l.yOf(pt.high), .001));
        expect(r.bottom, closeTo(l.yOf(pt.low), .001));
        expect(r.tlRadius.x, 6);
      }
      expect(p.colorOf(2), blue);
      expect(p.colorOf(0), const Color(0xFF7C8FC8));
      // The latest reading's two end values are written.
      expect(find.text('120'), findsOneWidget);
      expect(find.text('78'), findsOneWidget);
      expect(find.text('130'), findsNothing);
    });

    testWidgets('touching another capsule selects it and moves the labels', (
      t,
    ) async {
      final touched = <int>[];
      await t.pumpWidget(
        host(
          ChartKitRangeChart(
            series: series,
            minY: 60,
            maxY: 160,
            minX: -.5,
            maxX: 2.5,
            onTouch: touched.add,
            valueLabel: (c, v) => Text('${v.round()}'),
          ),
        ),
      );
      final box = t.getTopLeft(find.byType(ChartKitRangeChart));
      final g = await t.startGesture(box + const Offset(60, 80));
      await t.pump(const Duration(milliseconds: 150));
      await g.up();
      await t.pump();
      expect(touched, [0]);
      expect(find.text('130'), findsOneWidget);
      expect(find.text('120'), findsNothing);
    });

    testWidgets('time stays left to right under an RTL ambient', (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 200,
              height: 100,
              child: ChartKitRangeChart(series: series, minY: 60, maxY: 160),
            ),
          ),
        ),
      );
      final p =
          t
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint && w.painter is ChartKitRangePainter,
                    ),
                  )
                  .painter!
              as ChartKitRangePainter;
      expect(p.rectFor(0).center.dx, lessThan(p.rectFor(2).center.dx));
    });
  });

  group('stage strip', () {
    List<ChartKitStripButton> buttons() => [
      for (var i = 0; i < 4; i++)
        ChartKitStripButton(
          stops: [i],
          semanticsLabel: 'day $i',
          label: (context, selected) => Text('d$i${selected ? '*' : ''}'),
        ),
    ];

    Widget stage({ValueChanged<int>? onTouch}) => host(
      SizedBox(
        height: 208,
        child: ChartKitLineChart(
          series: [upper, lower],
          appearance: ChartKitAppearance.stage,
          surfaceColor: blue,
          dayButtons: buttons(),
          onTouch: onTouch,
          minX: 0,
          maxX: 3,
        ),
      ),
    );

    testWidgets('one button per day, each at least 48 tall', (t) async {
      await t.pumpWidget(stage());
      expect(find.byType(ChartKitDayStrip), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        final r = t.getRect(
          find.text('d$i*').evaluate().isNotEmpty
              ? find.text('d$i*')
              : find.text('d$i'),
        );
        expect(r.height, greaterThan(0));
      }
      final strip = t.getRect(find.byType(ChartKitDayStrip));
      expect(strip.height, greaterThanOrEqualTo(48));
      expect(find.bySemanticsLabel('day 2'), findsOneWidget);
    });

    testWidgets('latest day starts selected; tapping a day selects it', (
      t,
    ) async {
      final touched = <int>[];
      await t.pumpWidget(stage(onTouch: touched.add));
      expect(find.text('d3*'), findsOneWidget);
      await t.tap(find.text('d1'));
      await t.pump();
      expect(find.text('d1*'), findsOneWidget);
      expect(find.text('d3*'), findsNothing);
      expect(touched, [1]);
    });

    testWidgets('touching the plot moves the strip, and lifting keeps it', (
      t,
    ) async {
      await t.pumpWidget(stage());
      final box = t.getTopLeft(find.byType(ChartKitLineChart));
      final o = linePainter(t).offsetsFor(0);
      final g = await t.startGesture(box + Offset(o[0].dx + 1, 40));
      await t.pump(const Duration(milliseconds: 150));
      await g.up();
      await t.pump();
      expect(find.text('d0*'), findsOneWidget);
    });

    testWidgets('no floating tooltip card in stage', (t) async {
      await t.pumpWidget(
        host(
          ChartKitLineChart(
            series: [upper],
            appearance: ChartKitAppearance.stage,
            tooltipBuilder: (c, i) => const Text('tip'),
          ),
        ),
      );
      final box = t.getTopLeft(find.byType(ChartKitLineChart));
      final g = await t.startGesture(box + const Offset(100, 50));
      await t.pump(const Duration(milliseconds: 150));
      expect(find.text('tip'), findsNothing);
      await g.up();
    });
  });
}
