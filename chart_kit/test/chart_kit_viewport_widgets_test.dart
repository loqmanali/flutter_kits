import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_touch_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget frame(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(400, 400), disableAnimations: true),
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 200, child: child),
      ),
    ),
  ),
);

final points = line([for (var i = 0; i <= 100; i++) (i * 1.0, (i % 10) * 1.0)]);

ChartKitAxes axes({bool windowed = false}) => ChartKitAxes(
  xLabelHeight: 20,
  xLabels: [
    for (var i = 0; i <= 100; i += 25)
      ChartKitAxisLabel(i.toDouble(), Text('s$i')),
  ],
  xLabelsFor: windowed
      ? (lo, hi) => [
          for (var i = lo.ceil(); i <= hi; i += 5)
            ChartKitAxisLabel(i.toDouble(), Text('w$i')),
        ]
      : null,
);

ChartKitLineChart chart(
  ChartKitViewportController c, {
  ChartKitAxes? ax,
  String Function(int)? pointLabel,
}) => ChartKitLineChart(
  series: [points],
  minY: 0,
  maxY: 10,
  inset: 0,
  axes: ax ?? axes(),
  viewport: c,
  pointLabel: pointLabel,
  showSelectionMarker: true,
  onTouch: (_) {},
);

void main() {
  testWidgets('axis labels outside the window are dropped, not stacked', (
    t,
  ) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    for (final l in ['s0', 's25', 's50', 's75', 's100']) {
      expect(find.text(l), findsOneWidget);
    }
    c.zoomTo(const ChartKitViewport(minX: 40, maxX: 60));
    await t.pump();
    expect(find.text('s50'), findsOneWidget);
    for (final l in ['s0', 's25', 's75', 's100']) {
      expect(find.text(l), findsNothing);
    }
  });

  testWidgets('xLabelsFor asks for the labels of the visible window', (
    t,
  ) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c, ax: axes(windowed: true))));
    expect(find.text('s25'), findsOneWidget); // not zoomed: the fixed labels
    c.zoomTo(const ChartKitViewport(minX: 40, maxX: 60));
    await t.pump();
    expect(find.text('w40'), findsOneWidget);
    expect(find.text('w60'), findsOneWidget);
    expect(find.text('w35'), findsNothing);
    expect(find.text('s25'), findsNothing);
  });

  testWidgets('a zoomed chart clips to the plot; an unzoomed one does not', (
    t,
  ) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    final clips = find.descendant(
      of: find.byType(ChartKitLineChart),
      matching: find.byType(ClipRect),
    );
    expect(clips, findsNothing);
    c.zoomTo(const ChartKitViewport(minX: 40, maxX: 60));
    await t.pump();
    expect(clips, findsOneWidget);
    c.fit();
    await t.pump();
    expect(clips, findsNothing);
  });

  testWidgets('semantics nodes stand on the stops in the window only', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c, pointLabel: (i) => 'point $i')));
    expect(find.bySemanticsLabel(RegExp('^point ')), findsNWidgets(101));
    c.zoomTo(const ChartKitViewport(minX: 40, maxX: 49));
    await t.pump();
    // The ten in the window; the neighbours beside it have no node.
    expect(find.bySemanticsLabel(RegExp('^point ')), findsNWidgets(10));
    handle.dispose();
  });

  testWidgets('a selected stop panned out of view shows no marker', (t) async {
    final sel = ChartKitSelectionController(50);
    final c = ChartKitViewportController();
    await t.pumpWidget(
      frame(
        ChartKitLineChart(
          series: [points],
          minY: 0,
          maxY: 10,
          inset: 0,
          viewport: c,
          selectionController: sel,
          showSelectionMarker: true,
        ),
      ),
    );
    final marker = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ChartKitSelectionPainter,
    );
    expect(marker, findsOneWidget);
    c.zoomTo(const ChartKitViewport(minX: 0, maxX: 20));
    await t.pump();
    expect(marker, findsNothing);
    c.fit();
    await t.pump();
    expect(marker, findsOneWidget);
  });

  testWidgets('a candle chart nobody listens to claims no drag', (t) async {
    ChartKitCandleChart candles({ValueChanged<int>? onTouch}) =>
        ChartKitCandleChart(
          candles: [
            for (var i = 0; i < 10; i++) ChartKitCandle(i * 1.0, 5, 8, 2, 6),
          ],
          upColor: const Color(0xFF00AA00),
          downColor: const Color(0xFFAA0000),
          onTouch: onTouch,
        );
    await t.pumpWidget(frame(candles()));
    expect(find.byType(ChartKitTouchLayer), findsNothing);
    await t.pumpWidget(frame(candles(onTouch: (_) {})));
    expect(find.byType(ChartKitTouchLayer), findsOneWidget);
    final detector = t.widget<GestureDetector>(
      find.descendant(
        of: find.byType(ChartKitTouchLayer),
        matching: find.byType(GestureDetector),
      ),
    );
    expect(detector.onHorizontalDragUpdate, isNotNull);
    await t.pumpWidget(
      frame(
        ChartKitCandleChart(
          candles: const [ChartKitCandle(0, 5, 8, 2, 6)],
          upColor: const Color(0xFF00AA00),
          downColor: const Color(0xFFAA0000),
          onTouch: (_) {},
          dragSelects: false,
        ),
      ),
    );
    final off = t.widget<GestureDetector>(
      find.descendant(
        of: find.byType(ChartKitTouchLayer),
        matching: find.byType(GestureDetector),
      ),
    );
    expect(off.onHorizontalDragUpdate, isNull);
  });

  testWidgets('a chart given no viewport options adds no gesture recogniser', (
    t,
  ) async {
    await t.pumpWidget(
      frame(
        ChartKitLineChart(series: [points], minY: 0, maxY: 10, onTouch: (_) {}),
      ),
    );
    final d = t.widget<GestureDetector>(
      find.descendant(
        of: find.byType(ChartKitTouchLayer),
        matching: find.byType(GestureDetector),
      ),
    );
    expect(d.onScaleUpdate, isNull);
    expect(d.onDoubleTap, isNull);
  });
}
