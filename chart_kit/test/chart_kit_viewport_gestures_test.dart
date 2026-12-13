import 'package:chart_kit/chart_kit.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// 0..100 along x (4 px per unit in the 400 x 200 frame), 0..10 along y.
ChartKitLineChart chart(
  ChartKitViewportController? controller, {
  ChartKitZoom zoom = ChartKitZoom.x,
  bool pan = false,
  bool doubleTapReset = false,
  bool dragSelects = true,
  ValueChanged<int>? onTouch,
}) => ChartKitLineChart(
  series: [
    line([for (var i = 0; i <= 100; i++) (i.toDouble(), (i % 10).toDouble())]),
  ],
  minY: 0,
  maxY: 10,
  inset: 0,
  viewport: controller,
  zoom: zoom,
  pan: pan,
  doubleTapReset: doubleTapReset,
  dragSelects: dragSelects,
  onTouch: onTouch,
);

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

/// Drags by [dx] in two moves, the first past the recogniser's slop, and
///
Future<void> drag(WidgetTester t, Offset from, double dx) async {
  final g = await t.startGesture(from);
  await g.moveBy(Offset(dx.sign * 60, 0));
  await t.pump();
  await g.moveBy(Offset(dx, 0));
  await t.pump();
  await g.up();
}

void main() {
  testWidgets('a pinch zooms the window about its focal point', (t) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    expect(c.window.spanX, 100);
    final a = await t.startGesture(const Offset(150, 100), pointer: 1);
    final b = await t.startGesture(const Offset(250, 100), pointer: 2);
    // The fingers spread horizontally to twice their distance, round x = 200.
    await a.moveTo(const Offset(100, 100));
    await b.moveTo(const Offset(300, 100));
    await t.pump();
    expect(c.window.spanX, closeTo(50, 6));
    await a.up();
    await b.up();
  });

  testWidgets('zoom x leaves y alone; zoom xy narrows both', (t) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    c.zoomBy(2, x: 50, y: null);
    await t.pump();
    expect(c.window.spanY, 10);
    final xy = ChartKitViewportController();
    await t.pumpWidget(frame(chart(xy, zoom: ChartKitZoom.xy)));
    final a = await t.startGesture(const Offset(150, 100), pointer: 1);
    final b = await t.startGesture(const Offset(250, 100), pointer: 2);
    await a.moveTo(const Offset(100, 100));
    await b.moveTo(const Offset(300, 100));
    await t.pump();
    expect(xy.window.spanY, lessThan(10));
    await a.up();
    await b.up();
  });

  testWidgets('the mouse wheel zooms about the cursor', (t) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(const Offset(100, 100)));
    await t.sendEventToBinding(mouse.scroll(const Offset(0, -120)));
    await t.pump();
    expect(c.window.spanX, lessThan(100));
    // x = 25 sits under the cursor (100 px of 400) before and after.
    expect(c.window.minX + .25 * c.window.spanX, closeTo(25, .01));
    await t.sendEventToBinding(mouse.scroll(const Offset(0, 240)));
    await t.pump();
    expect(c.window.spanX, greaterThan(100 * .9));
  });

  testWidgets('a trackpad pinch zooms once, not twice', (t) async {
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c)));
    final pad = TestPointer(2, PointerDeviceKind.trackpad);
    await t.sendEventToBinding(pad.panZoomStart(const Offset(200, 100)));
    await t.sendEventToBinding(
      pad.panZoomUpdate(const Offset(200, 100), scale: 2),
    );
    await t.pump();
    expect(c.window.spanX, closeTo(50, .5));
    expect(c.window.minX + .5 * c.window.spanX, closeTo(50, .5));
    await t.sendEventToBinding(pad.panZoomEnd());
  });

  testWidgets('a drag pans a zoomed chart and stops at the edge', (t) async {
    final c = ChartKitViewportController(
      initial: const ChartKitViewport(minX: 40, maxX: 60),
    );
    await t.pumpWidget(frame(chart(c, pan: true, dragSelects: false)));
    expect(c.window.minX, 40);
    // The finger travels 60 + 80 px; the window shows 20 units over 400 px,
    // so 20 px a unit: it follows the finger, 7 units left.
    await drag(t, const Offset(100, 100), 80);
    expect(c.window.minX, closeTo(33, .01));
    expect(c.window.spanX, closeTo(20, .001));
    await drag(t, const Offset(100, 100), 390);
    await drag(t, const Offset(100, 100), 390);
    expect(c.window.minX, 0);
    expect(c.window.maxX, 20);
  });

  testWidgets('with dragSelects a one-finger drag selects until zoomed', (
    t,
  ) async {
    final picked = <int>[];
    final c = ChartKitViewportController();
    await t.pumpWidget(frame(chart(c, pan: true, onTouch: picked.add)));
    await drag(t, const Offset(100, 100), 120);
    expect(picked, isNotEmpty);
    expect(c.window.spanX, 100); // nothing panned
    c.zoomTo(const ChartKitViewport(minX: 40, maxX: 60));
    await t.pump();
    picked.clear();
    await drag(t, const Offset(200, 100), -120);
    expect(c.window.minX, greaterThan(40)); // zoomed: it pans
  });

  testWidgets('a tap still selects while zoomed', (t) async {
    final picked = <int>[];
    final c = ChartKitViewportController(
      initial: const ChartKitViewport(minX: 40, maxX: 60),
    );
    await t.pumpWidget(frame(chart(c, pan: true, onTouch: picked.add)));
    await t.tapAt(const Offset(200, 100)); // the middle: x = 50
    await t.pump();
    expect(picked, [50]);
  });

  testWidgets('a double tap resets to the initial window when asked', (
    t,
  ) async {
    final c = ChartKitViewportController(
      initial: const ChartKitViewport(minX: 40, maxX: 60),
    );
    await t.pumpWidget(frame(chart(c, pan: true, doubleTapReset: true)));
    c.zoomTo(const ChartKitViewport(minX: 10, maxX: 20));
    await t.pump();
    await t.tapAt(const Offset(200, 100));
    await t.pump(const Duration(milliseconds: 50));
    await t.tapAt(const Offset(200, 100));
    await t.pump(kDoubleTapTimeout);
    expect(c.window.minX, 40);
    expect(c.window.maxX, 60);
  });

  testWidgets('with every gesture off the chart adds no gesture layer', (
    t,
  ) async {
    await t.pumpWidget(frame(chart(null, zoom: ChartKitZoom.none)));
    expect(find.byType(GestureDetector), findsNothing);
  });
}
