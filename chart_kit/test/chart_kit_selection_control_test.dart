import 'dart:ui' show PointerDeviceKind;

import 'package:chart_kit/chart_kit.dart';
import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const _press = Duration(milliseconds: 150);
const _blue = Color(0xFF20419C);

ChartKitLineSeries _series() =>
    line([(0, 10), (1, 20), (2, 15), (3, 30)], dotRadius: 3);

Widget _host(Widget child, {double width = 360}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: Size(width, 400), disableAnimations: true),
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: 208, child: child),
      ),
    ),
  ),
);

Finder get _marker => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is ChartKitSelectionPainter,
);

ChartKitLineChart _chart({
  ChartKitSelectionController? controller,
  ValueChanged<ChartKitTouch>? onSelectionChanged,
  ValueChanged<int>? onTouch,
  bool hoverSelects = true,
  bool dragSelects = true,
  ChartKitAppearance appearance = ChartKitAppearance.classic,
  String Function(int)? pointLabel,
}) => ChartKitLineChart(
  series: [_series()],
  appearance: appearance,
  surfaceColor: _blue,
  showSelectionMarker: true,
  tooltipBuilder: (context, i) => Text('tip $i'),
  selectionController: controller,
  onSelectionChanged: onSelectionChanged,
  onTouch: onTouch,
  hoverSelects: hoverSelects,
  dragSelects: dragSelects,
  pointLabel: pointLabel,
);

void main() {
  testWidgets('a controller shows the marker and tooltip at its stop', (
    t,
  ) async {
    final c = ChartKitSelectionController();
    addTearDown(c.dispose);
    await t.pumpWidget(_host(_chart(controller: c)));
    expect(_marker, findsNothing);
    expect(find.text('tip 2'), findsNothing);
    c.value = 2;
    await t.pump();
    expect(_marker, findsOneWidget);
    expect(find.text('tip 2'), findsOneWidget);
    c.value = null;
    await t.pump();
    expect(_marker, findsNothing);
    expect(find.textContaining('tip'), findsNothing);
    c.value = 99; // out of range reads as nothing, never throws
    await t.pump();
    expect(_marker, findsNothing);
  });

  testWidgets('with a controller, lifting the finger keeps the selection', (
    t,
  ) async {
    final c = ChartKitSelectionController();
    addTearDown(c.dispose);
    await t.pumpWidget(_host(_chart(controller: c)));
    final g = await t.startGesture(const Offset(180, 100));
    await t.pump(_press);
    expect(c.value, isNotNull);
    await g.up();
    await t.pump(const Duration(milliseconds: 400));
    expect(c.value, isNotNull);
    expect(find.textContaining('tip'), findsOneWidget);
  });

  testWidgets('without a controller the line chart still hides on release', (
    t,
  ) async {
    await t.pumpWidget(_host(_chart()));
    final g = await t.startGesture(const Offset(180, 100));
    await t.pump(_press);
    expect(find.textContaining('tip'), findsOneWidget);
    await g.up();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('tip'), findsNothing);
  });

  testWidgets('a semantics tap updates the controller', (t) async {
    final handle = t.ensureSemantics();
    final c = ChartKitSelectionController();
    addTearDown(c.dispose);
    final kinds = <ChartKitTouchKind>[];
    await t.pumpWidget(
      _host(
        _chart(
          controller: c,
          pointLabel: (i) => 'point $i',
          onSelectionChanged: (e) => kinds.add(e.kind),
        ),
      ),
    );
    t.semantics.tap(find.semantics.byLabel('point 3'));
    await t.pump();
    expect(c.value, 3);
    expect(kinds.last, ChartKitTouchKind.semantics);
    handle.dispose();
  });

  testWidgets('a day-strip tap updates the controller', (t) async {
    final c = ChartKitSelectionController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      _host(
        ChartKitLineChart(
          series: [_series()],
          appearance: ChartKitAppearance.stage,
          surfaceColor: _blue,
          selectionController: c,
          dayButtons: [
            for (var i = 0; i < 4; i++)
              ChartKitStripButton(
                stops: [i],
                semanticsLabel: 'day $i',
                label: (context, selected) => Text('d$i'),
              ),
          ],
        ),
      ),
    );
    await t.tap(find.text('d1'));
    await t.pump();
    expect(c.value, 1);
  });

  group('onSelectionChanged', () {
    testWidgets('down, move and up, with positions', (t) async {
      final events = <ChartKitTouch>[];
      final onTouch = <int>[];
      await t.pumpWidget(
        _host(_chart(onSelectionChanged: events.add, onTouch: onTouch.add)),
      );
      final g = await t.startGesture(const Offset(20, 100));
      await t.pump(_press);
      expect(events.first.kind, ChartKitTouchKind.down);
      expect(events.first.index, 0);
      expect(events.first.localPosition, isNotNull);
      await g.moveTo(const Offset(340, 100));
      await t.pump();
      expect(
        events.any((e) => e.kind == ChartKitTouchKind.move && e.index == 3),
        isTrue,
      );
      await g.up();
      await t.pump();
      expect(
        events.last.kind,
        anyOf(ChartKitTouchKind.up, ChartKitTouchKind.cancel),
      );
      expect(events.last.index, isNull);
      expect(events.last.localPosition, isNull);
      expect(onTouch.first, 0); // the old callback keeps working
      expect(onTouch.last, 3);
    });

    testWidgets('a long press reports longPress and holds until it ends', (
      t,
    ) async {
      final events = <ChartKitTouch>[];
      await t.pumpWidget(_host(_chart(onSelectionChanged: events.add)));
      final g = await t.startGesture(const Offset(180, 100));
      await t.pump(const Duration(seconds: 1));
      expect(events.any((e) => e.kind == ChartKitTouchKind.longPress), isTrue);
      expect(find.textContaining('tip'), findsOneWidget);
      await g.up();
      await t.pump();
      expect(events.last.index, isNull);
    });

    testWidgets('a mouse hover selects, leaving clears; touch never hovers', (
      t,
    ) async {
      final events = <ChartKitTouch>[];
      await t.pumpWidget(_host(_chart(onSelectionChanged: events.add)));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(400, 300));
      await t.pump();
      await mouse.moveTo(const Offset(180, 100));
      await t.pump();
      expect(events.last.kind, ChartKitTouchKind.hover);
      expect(find.textContaining('tip'), findsOneWidget);
      await mouse.moveTo(const Offset(400, 300));
      await t.pump();
      expect(events.last.kind, ChartKitTouchKind.hoverExit);
      expect(events.last.index, isNull);
      expect(find.textContaining('tip'), findsNothing);
    });

    testWidgets('hoverSelects:false ignores the mouse', (t) async {
      final events = <ChartKitTouch>[];
      await t.pumpWidget(
        _host(_chart(onSelectionChanged: events.add, hoverSelects: false)),
      );
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(400, 300));
      await mouse.moveTo(const Offset(180, 100));
      await t.pump();
      expect(events, isEmpty);
    });

    testWidgets('setting the controller reports programmatic', (t) async {
      final c = ChartKitSelectionController();
      addTearDown(c.dispose);
      final events = <ChartKitTouch>[];
      await t.pumpWidget(
        _host(_chart(controller: c, onSelectionChanged: events.add)),
      );
      c.value = 1;
      await t.pump();
      expect(events.single.kind, ChartKitTouchKind.programmatic);
      expect(events.single.index, 1);
      expect(events.single.localPosition, isNull);
    });
  });

  testWidgets('bar and range charts accept the controller too', (t) async {
    final c = ChartKitSelectionController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      _host(
        ChartKitBarChart(
          bars: [
            for (var i = 0; i < 3; i++)
              ChartKitBar(value: i * 2.0 + 1, color: _blue),
          ],
          barWidth: 20,
          maxY: 6,
          tooltipBuilder: (context, i) => Text('bar $i'),
          selectionController: c,
        ),
      ),
    );
    c.value = 1;
    await t.pump();
    expect(find.text('bar 1'), findsOneWidget);
    final r = ChartKitSelectionController(0);
    addTearDown(r.dispose);
    await t.pumpWidget(
      _host(
        ChartKitRangeChart(
          series: ChartKitRangeSeries(
            points: [
              for (var i = 0; i < 3; i++)
                ChartKitRangePoint(i.toDouble(), 2, 5),
            ],
            color: _blue,
          ),
          minY: 0,
          maxY: 6,
          selectionController: r,
          valueLabel: (context, v) => Text('end $v'),
        ),
      ),
    );
    expect(find.text('end 5.0'), findsOneWidget);
    r.value = 2;
    await t.pump();
    expect(find.text('end 5.0'), findsOneWidget);
  });

  testWidgets('dragSelects:false lets a horizontal parent scroll win', (
    t,
  ) async {
    Widget page(bool drag) => _host(
      PageView(
        children: [
          _chart(dragSelects: drag),
          const SizedBox(),
        ],
      ),
    );
    await t.pumpWidget(page(true));
    final on = PageController(); // chart wins the drag: the page stays
    on.dispose();
    await t.drag(find.byType(ChartKitLineChart), const Offset(-300, 0));
    await t.pumpAndSettle();
    expect(find.byType(ChartKitLineChart), findsOneWidget);
    expect(t.getTopLeft(find.byType(ChartKitLineChart)).dx, 0);

    await t.pumpWidget(page(false));
    await t.drag(find.byType(ChartKitLineChart), const Offset(-300, 0));
    await t.pumpAndSettle();
    expect(find.byType(ChartKitLineChart), findsNothing); // page turned
  });

  testWidgets('with dragSelects:false a tap still selects', (t) async {
    final touched = <int>[];
    await t.pumpWidget(_host(_chart(dragSelects: false, onTouch: touched.add)));
    await t.tapAt(const Offset(180, 100));
    await t.pump();
    expect(touched, isNotEmpty);
    // a mouse primary press, for coverage of the button constant
    expect(kPrimaryButton, isNonZero);
  });
}
