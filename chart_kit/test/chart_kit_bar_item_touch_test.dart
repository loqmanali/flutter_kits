import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _red = Color(0xFFCC0000);
const _blue = Color(0xFF0000CC);

Widget _host(ChartKitBarChart chart) => MaterialApp(
  theme: ThemeData(extensions: const [ChartKitTheme()]),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 200, height: 100, child: chart),
    ),
  ),
);

void main() {
  testWidgets('a touch inside a stack reports the segment under it', (
    tester,
  ) async {
    final touches = <ChartKitTouch>[];
    await tester.pumpWidget(
      _host(
        ChartKitBarChart(
          barWidth: 20,
          maxY: 100,
          stacks: const [
            ChartKitBarStack(0, [
              ChartKitBarSegment(20, _red),
              ChartKitBarSegment(30, _blue),
              ChartKitBarSegment(10, _red),
            ]),
            ChartKitBarStack(1, [ChartKitBarSegment(5, _red)]),
          ],
          onSelectionChanged: touches.add,
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(ChartKitBarChart));
    // 2 stacks over -.5..1.5 in 200 px: the first is centred at 50; a
    // segment's value is its height in px (100 px for 100 units).
    for (final (y, item) in [(90.0, 0), (65.0, 1), (45.0, 2), (10.0, null)]) {
      touches.clear();
      await tester.tapAt(origin + Offset(50, y));
      await tester.pump(const Duration(seconds: 1));
      final down = touches.firstWhere((t) => t.kind == ChartKitTouchKind.down);
      expect((down.index, down.itemIndex), (0, item), reason: 'y $y');
    }
  });

  testWidgets('a drag from one segment to another in a stop fires move', (
    tester,
  ) async {
    final touches = <ChartKitTouch>[];
    await tester.pumpWidget(
      _host(
        ChartKitBarChart(
          barWidth: 20,
          maxY: 100,
          stacks: const [
            ChartKitBarStack(0, [
              ChartKitBarSegment(20, _red),
              ChartKitBarSegment(30, _blue),
            ]),
            ChartKitBarStack(1, [ChartKitBarSegment(5, _red)]),
          ],
          onSelectionChanged: touches.add,
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(ChartKitBarChart));
    final g = await tester.startGesture(origin + const Offset(50, 90));
    await g.moveTo(origin + const Offset(52, 80));
    await g.moveTo(origin + const Offset(54, 65));
    await g.moveTo(origin + const Offset(55, 62));
    await g.up();
    await tester.pump(const Duration(seconds: 1));
    final moves = [
      for (final t in touches)
        if (t.kind == ChartKitTouchKind.move) (t.index, t.itemIndex),
    ];
    expect(moves, contains((0, 1)));
  });

  testWidgets('a drag from one rod to another in a group fires move', (
    tester,
  ) async {
    final touches = <ChartKitTouch>[];
    await tester.pumpWidget(
      _host(
        ChartKitBarChart(
          barWidth: 10,
          maxY: 100,
          barSpace: 4,
          groups: const [
            ChartKitBarGroup(0, [
              ChartKitBar(value: 10, color: _red),
              ChartKitBar(value: 20, color: _blue),
              ChartKitBar(value: 30, color: _red),
            ]),
            ChartKitBarGroup(1, [ChartKitBar(value: 5, color: _red)]),
          ],
          onSelectionChanged: touches.add,
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(ChartKitBarChart));
    // Group 0 spans 50 +- 19: rods centred at 36, 50 and 64.
    final g = await tester.startGesture(origin + const Offset(36, 50));
    await g.moveTo(origin + const Offset(56, 50)); // past the drag slop
    await g.moveTo(origin + const Offset(50, 50));
    await g.moveTo(origin + const Offset(64, 50));
    await g.up();
    await tester.pump(const Duration(seconds: 1));
    final moves = [
      for (final t in touches)
        if (t.kind == ChartKitTouchKind.move) (t.index, t.itemIndex),
    ];
    expect(moves, containsAll([(0, 1), (0, 2)]));
  });
}
