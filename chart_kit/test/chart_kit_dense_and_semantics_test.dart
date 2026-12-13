import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_label_step.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _blue = Color(0xFF20419C);
const _style = TextStyle(fontSize: 11);

ChartKitLineSeries _series(int n, {double base = 100}) => ChartKitLineSeries(
  points: [
    for (var i = 0; i < n; i++) ChartKitPoint(i.toDouble(), base + i % 5),
  ],
  color: _blue,
  strokeWidth: 3,
  dotRadius: 4,
);

Widget _host(Widget child, {double width = 360, TextDirection? dir}) =>
    MaterialApp(
      builder: (context, app) =>
          Directionality(textDirection: dir ?? TextDirection.ltr, child: app!),
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 400), disableAnimations: true),
        child: Scaffold(
          body: Center(
            child: SizedBox(width: width, height: 208, child: child),
          ),
        ),
      ),
    );

ChartKitAxes _dailyAxes(int n) => ChartKitAxes(
  xLabelHeight: 24,
  xLabels: [
    for (var i = 0; i < n; i++)
      ChartKitAxisLabel(
        i.toDouble(),
        Text(
          '${i + 1} Dec',
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: _style,
        ),
        text: '${i + 1} Dec',
        textStyle: _style,
      ),
  ],
);

Rect _global(SemanticsNode node, double ratio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final t = n.transform;
    if (t != null) rect = MatrixUtils.transformRect(t, rect);
  }
  return Rect.fromLTRB(
    rect.left / ratio,
    rect.top / ratio,
    rect.right / ratio,
    rect.bottom / ratio,
  );
}

void main() {
  group('label step', () {
    for (final appearance in ChartKitAppearance.values.where(
      (a) => a != ChartKitAppearance.capsule,
    )) {
      testWidgets('${appearance.name}: 30 daily labels never overlap at 360', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            ChartKitLineChart(
              appearance: appearance,
              series: [_series(30)],
              axes: _dailyAxes(30),
            ),
          ),
        );
        final box = tester.getRect(find.byType(ChartKitLineChart));
        final rects = [
          for (final p in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            if (p.text.toPlainText().endsWith('Dec'))
              p.localToGlobal(Offset.zero) & p.size,
        ]..sort((a, b) => a.left.compareTo(b.left));
        expect(rects.length, inInclusiveRange(2, 29));
        for (var i = 1; i < rects.length; i++) {
          expect(rects[i - 1].right + 8, lessThanOrEqualTo(rects[i].left));
        }
        for (final r in rects) {
          expect(r.left, greaterThanOrEqualTo(box.left - .01));
          expect(r.right, lessThanOrEqualTo(box.right + .01));
        }
        // The newest label is always kept.
        expect(find.text('30 Dec'), findsOneWidget);
      });
    }

    testWidgets('labels that fit are all kept', (tester) async {
      await tester.pumpWidget(
        _host(ChartKitLineChart(series: [_series(4)], axes: _dailyAxes(4))),
      );
      for (final d in ['1 Dec', '2 Dec', '3 Dec', '4 Dec']) {
        expect(find.text(d), findsOneWidget);
      }
    });

    testWidgets('the theme gap decides how many labels stay', (tester) async {
      Future<int> kept(double gap) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(extensions: [ChartKitTheme(axisLabelGap: gap)]),
            home: MediaQuery(
              data: const MediaQueryData(size: Size(360, 400)),
              child: Scaffold(
                body: SizedBox(
                  width: 360,
                  height: 208,
                  child: ChartKitLineChart(
                    series: [_series(5)],
                    axes: _dailyAxes(5),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return find.textContaining('Dec').evaluate().length;
      }

      final loose = await kept(0);
      final tight = await kept(100);
      expect(loose, 5);
      expect(tight, lessThan(loose));
    });

    test('step counts back from the last label', () {
      Rect at(double l) => Rect.fromLTWH(l, 0, 30, 10);
      final rects = [for (var i = 0; i < 7; i++) at(i * 20.0)];
      expect(chartKitLabelStep(rects, 8), [0, 2, 4, 6]);
    });
  });

  group('dense view', () {
    ChartKitLineSeries at(ChartKitAppearance a, int n, int index) =>
        _series(n).resolved(
          color: _blue,
          strokeWidth: 2,
          look: ChartKitLook.defaultsFor(a),
          index: index,
          dense: n > ChartKitLook.defaultsFor(a).denseAfter,
        );

    test('hairline and stage: dots 8 and dash 4 3 past 20 points', () {
      for (final a in [ChartKitAppearance.hairline, ChartKitAppearance.stage]) {
        expect(at(a, 21, 1).dotRadius, 4);
        expect(at(a, 21, 1).dash, [4, 3]);
        expect(at(a, 20, 1).dotRadius, 5);
        expect(at(a, 20, 1).dash, [6, 4]);
      }
    });

    test('classic keeps its numbers however many points', () {
      final s = at(ChartKitAppearance.classic, 40, 1);
      expect(s.dotRadius, 4);
      expect(s.strokeWidth, 3);
      expect(s.dash, isEmpty);
    });

    testWidgets('a chart of 21 points paints the dense dots, every point', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          ChartKitLineChart(
            appearance: ChartKitAppearance.hairline,
            series: [_series(21), _series(21, base: 60)],
          ),
        ),
      );
      final painter = tester
          .widget<CustomPaint>(
            find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is ChartKitLinePainter,
            ),
          )
          .painter!;
      final series = (painter as ChartKitLinePainter).series;
      expect(series[0].dotRadius, 4);
      expect(series[1].dash, [4, 3]);
      expect(series[0].points.length, 21);
    });
  });

  group('capsule width', () {
    ChartKitRangeSeries range(List<double> xs) => ChartKitRangeSeries(
      points: [for (final x in xs) ChartKitRangePoint(x, 70, 120)],
      color: _blue,
    );

    Future<double> widthOf(WidgetTester t, List<double> xs) async {
      await t.pumpWidget(
        _host(ChartKitRangeChart(series: range(xs), minY: 50, maxY: 150)),
      );
      final p = t
          .widget<CustomPaint>(
            find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is ChartKitRangePainter,
            ),
          )
          .painter!;
      return (p as ChartKitRangePainter).width;
    }

    testWidgets('12 normally, 8 when 3 readings share one day', (t) async {
      expect(await widthOf(t, [0, 1, 1.2, 2]), 12);
      expect(await widthOf(t, [0, 1, 1.2, 0.8, 2]), 8);
    });
  });

  group('point semantics', () {
    final xs = [for (var i = 0; i < 5; i++) i.toDouble()];

    testWidgets('one node per point, in order, on the marks, tap selects', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final touched = <int>[];
      await tester.pumpWidget(
        _host(
          ChartKitLineChart(
            series: [_series(5)],
            onTouch: touched.add,
            pointLabel: (i) => 'point $i',
          ),
          dir: TextDirection.rtl,
        ),
      );
      final nodes = find.semantics
          .byLabel(RegExp('^point '))
          .evaluate()
          .toList();
      expect(nodes.length, xs.length);
      nodes.sort((a, b) => a.label.compareTo(b.label));
      final rects = [
        for (final n in nodes) _global(n, tester.view.devicePixelRatio),
      ];
      final box = tester.getRect(find.byType(ChartKitLineChart));
      for (var i = 1; i < rects.length; i++) {
        // Time order, left to right, even under an RTL ambient direction.
        expect(rects[i].center.dx, greaterThan(rects[i - 1].center.dx));
      }
      for (final r in rects) {
        expect(box.contains(r.center), isTrue, reason: '$r in $box');
      }
      // 5 points over 360 dp: the first node stands on the first mark.
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint && w.painter is ChartKitLinePainter,
                    ),
                  )
                  .painter!
              as ChartKitLinePainter;
      for (final (i, r) in rects.indexed) {
        final mark =
            painter.layout.offsetOf(painter.series.first.points[i]) +
            box.topLeft;
        expect(r.contains(mark), isTrue, reason: 'node $i holds its mark');
      }
      tester.semantics.tap(find.semantics.byLabel('point 3'));
      await tester.pump();
      expect(touched, [3]);
      handle.dispose();
    });

    testWidgets('no callback, no new nodes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(ChartKitLineChart(series: [_series(5)])));
      expect(find.semantics.byLabel(RegExp('point')), findsNothing);
      handle.dispose();
    });

    testWidgets('bars and capsules carry one node per bar', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          ChartKitBarChart(
            bars: [
              for (var i = 0; i < 4; i++)
                const ChartKitBar(value: 3, color: _blue),
            ],
            barWidth: 10,
            maxY: 5,
            pointLabel: (i) => 'bar $i',
          ),
        ),
      );
      expect(find.semantics.byLabel(RegExp('^bar ')), findsNWidgets(4));
      await tester.pumpWidget(
        _host(
          ChartKitRangeChart(
            series: ChartKitRangeSeries(
              points: [
                for (var i = 0; i < 3; i++)
                  ChartKitRangePoint(i.toDouble(), 70, 120),
              ],
              color: _blue,
            ),
            minY: 50,
            maxY: 150,
            pointLabel: (i) => 'range $i',
          ),
        ),
      );
      expect(find.semantics.byLabel(RegExp('^range ')), findsNWidgets(3));
      handle.dispose();
    });
  });
}
