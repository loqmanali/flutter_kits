import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chart_kit/src/chart_kit_axes.dart';
import 'package:chart_kit/src/chart_kit_plot_layout.dart';
import 'package:chart_kit/src/chart_kit_point.dart';
import 'package:chart_kit/src/chart_kit_touch.dart';
import 'package:chart_kit/src/chart_kit_scatter_chart.dart';
import 'package:chart_kit/src/chart_kit_scatter_model.dart';
import 'package:chart_kit/src/chart_kit_scatter_painter.dart';
import 'package:chart_kit/src/chart_kit_scatter_series.dart';
import 'package:chart_kit/src/chart_kit_scatter_shape.dart';
import 'package:chart_kit/src/chart_kit_scatter_style.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Records every canvas call with its arguments.
final class _Recording implements Canvas {
  final calls = <(String, List<Object?>)>[];
  @override
  dynamic noSuchMethod(Invocation i) {
    calls.add((i.memberName.toString(), i.positionalArguments));
    return null;
  }

  int count(String name) =>
      calls.where((c) => c.$1 == 'Symbol("$name")').length;
}

ChartKitPlotLayout layoutOf(
  Size size, {
  double minX = 0,
  double maxX = 1,
  double minY = 0,
  double maxY = 1,
  double inset = 0,
}) => ChartKitPlotLayout(
  size: size,
  axes: const ChartKitAxes(),
  minX: minX,
  maxX: maxX,
  minY: minY,
  maxY: maxY,
  inset: inset,
);

const _red = Color(0xFFCC2222);
const _blue = Color(0xFF2222CC);
const _size = Size(200, 100);

ChartKitPlotLayout _layout({double inset = 0}) =>
    layoutOf(_size, minX: 0, maxX: 10, minY: 0, maxY: 10, inset: inset);

ChartKitScatterSeries _series(
  List<(double, double)> p, {
  Color color = _red,
  double radius = 4,
  ChartKitScatterShape shape = ChartKitScatterShape.circle,
}) => ChartKitScatterSeries(
  points: [for (final (x, y) in p) ChartKitScatterPoint(x, y)],
  color: color,
  radius: radius,
  shape: shape,
);

_Recording _paint(List<ChartKitScatterSeries> s, ChartKitPlotLayout layout) {
  final canvas = _Recording();
  ChartKitScatterPainter(
    model: ChartKitScatterModel(s),
    layout: layout,
  ).paint(canvas as Canvas, _size);
  return canvas;
}

Widget _host(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(360, 400), disableAnimations: true),
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, height: 240, child: child),
      ),
    ),
  ),
);

void main() {
  group('painting', () {
    test('a circle bucket draws its points at the layout positions', () {
      final canvas = _paint([
        _series([(0, 0), (5, 5), (10, 10)]),
      ], _layout());
      expect(canvas.calls.length, 1);
      final (name, args) = canvas.calls.single;
      expect(name, 'Symbol("drawRawPoints")');
      expect(args[0], ui.PointMode.points);
      expect(args[1] as Float32List, [0, 100, 100, 50, 200, 0]);
      final paint = args[2] as Paint;
      expect(paint.color.toARGB32(), _red.toARGB32());
      expect(paint.strokeWidth, 8);
      expect(paint.strokeCap, StrokeCap.round);
    });

    test('unsorted x lands where it belongs', () {
      final canvas = _paint([
        _series([(10, 0), (0, 10), (5, 5)]),
      ], _layout());
      expect(canvas.calls.single.$2[1] as Float32List, [
        200,
        100,
        0,
        0,
        100,
        50,
      ]);
    });

    test('inset pulls the data area in by that much', () {
      final canvas = _paint([
        _series([(0, 0)]),
      ], _layout(inset: 4));
      expect(canvas.calls.single.$2[1] as Float32List, [4, 96]);
    });

    test('buckets by colour, radius and shape: one call each', () {
      final series = [
        _series([for (var i = 0; i < 500; i++) (i / 50, i / 50)]),
        _series([(1, 2), (3, 4)], color: _blue),
        _series([(1, 1)], radius: 6),
        _series([
          for (var i = 0; i < 300; i++) (i / 30, 5),
        ], shape: ChartKitScatterShape.square),
        _series([(2, 2)], shape: ChartKitScatterShape.triangle, color: _blue),
        _series(
          [(3, 3), (4, 4)],
          shape: ChartKitScatterShape.triangle,
          color: _blue,
        ),
      ];
      final canvas = _paint(series, _layout());
      expect(canvas.count('drawRawPoints'), 3);
      expect(canvas.count('drawPath'), 2);
      expect(canvas.count('drawCircle'), 0);
      expect(canvas.calls.length, 5);
    });

    test('a per-point colour and a bubble radius make their own buckets', () {
      final model = ChartKitScatterModel([
        ChartKitScatterSeries(
          color: _red,
          radiusOf: (v) => ChartKitScatterStyle.bubbleRadius(
            v,
            min: 0,
            max: 100,
            minRadius: 2,
            maxRadius: 12,
          ),
          points: const [
            ChartKitScatterPoint(1, 1, value: 0),
            ChartKitScatterPoint(2, 2, value: 100),
            ChartKitScatterPoint(3, 3, value: 25),
            ChartKitScatterPoint(4, 4, radius: 7, value: 100),
            ChartKitScatterPoint(5, 5, color: _blue),
          ],
        ),
      ]);
      expect(model.radii, [2, 12, 7, 7, 4]);
      expect(model.buckets.length, 4);
      expect(model.colors[4], _blue);
      expect(model.maxRadius, 12);
    });

    test('non-finite points keep their index but are not drawn', () {
      final series = [
        _series([(1, 1), (double.nan, 2), (3, double.infinity), (4, 4)]),
      ];
      final model = ChartKitScatterModel(series);
      expect(model.length, 4);
      expect(model.finite, [0, 3]);
      expect(_paint(series, _layout()).calls.single.$2[1], hasLength(4));
    });

    test('a zero radius draws nothing', () {
      expect(
        _paint([
          _series([(1, 1)], radius: 0),
        ], _layout()).calls,
        isEmpty,
      );
    });
  });

  group('path buckets', () {
    test('a path bucket covers its polygons and only them', () {
      final canvas = _paint([
        _series([(5, 5)], shape: ChartKitScatterShape.diamond),
      ], _layout());
      final path = canvas.calls.single.$2[0] as Path;
      expect(path.getBounds(), const Rect.fromLTRB(96, 46, 104, 54));
      expect(path.contains(const Offset(100, 50)), isTrue);
      expect(path.contains(const Offset(96.5, 46.5)), isFalse);
    });
  });

  group('widget', () {
    ChartKitScatterChart chart({
      ChartKitSelectionController? controller,
      ValueChanged<ChartKitTouch>? onSelectionChanged,
      ValueChanged<int>? onTouch,
      String Function(int)? pointLabel,
      Widget Function(BuildContext, int)? tooltip,
    }) => ChartKitScatterChart(
      series: [
        _series([(9, 9), (1, 1)]),
        _series([(5, 5), (1, 9)], color: _blue),
      ],
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: 10,
      selectionController: controller,
      onSelectionChanged: onSelectionChanged,
      onTouch: onTouch,
      pointLabel: pointLabel,
      tooltipBuilder: tooltip,
    );

    // The chart is 360 x 240, inset by the largest radius.
    Offset at(double x, double y) => layoutOf(
      const Size(360, 240),
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: 10,
      inset: 4,
    ).offsetOf(ChartKitPoint(x, y));

    testWidgets('a tap selects the 2D-nearest flat index and reports it', (
      tester,
    ) async {
      final taps = <int>[];
      final events = <ChartKitTouch>[];
      final controller = ChartKitSelectionController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          chart(
            controller: controller,
            onTouch: taps.add,
            onSelectionChanged: events.add,
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byType(ChartKitScatterChart));
      await tester.tapAt(origin + at(5, 5) + const Offset(3, -2));
      expect(controller.value, 2);
      expect(taps, [2]);
      await tester.tapAt(origin + at(1, 9));
      expect(controller.value, 3);
      // A controller keeps the selection through lifting the finger.
      expect(events.last.kind, ChartKitTouchKind.up);
      expect(controller.value, 3);
      // Nothing near: reported as a null event, selection kept.
      await tester.tapAt(origin + at(9, 1));
      expect(events.any((e) => e.index == null), isTrue);
      expect(controller.value, 3);
    });

    testWidgets('without a controller, lifting the finger clears', (
      tester,
    ) async {
      final events = <ChartKitTouch>[];
      await tester.pumpWidget(_host(chart(onSelectionChanged: events.add)));
      final origin = tester.getTopLeft(find.byType(ChartKitScatterChart));
      final gesture = await tester.startGesture(origin + at(1, 1));
      await tester.pump(const Duration(milliseconds: 150));
      expect(events.first.index, 1);
      await gesture.up();
      await tester.pump();
      expect(events.last.index, isNull);
      expect(events.last.kind, ChartKitTouchKind.up);
    });

    testWidgets('a controller write is reported as programmatic and draws', (
      tester,
    ) async {
      final events = <ChartKitTouch>[];
      final controller = ChartKitSelectionController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          chart(
            controller: controller,
            onSelectionChanged: events.add,
            tooltip: (_, i) => Text('tip $i'),
          ),
        ),
      );
      expect(find.text('tip 3'), findsNothing);
      controller.value = 3;
      await tester.pump();
      expect(events.single.kind, ChartKitTouchKind.programmatic);
      expect(events.single.index, 3);
      expect(find.text('tip 3'), findsOneWidget);
      controller.clear();
      await tester.pump();
      expect(find.text('tip 3'), findsNothing);
    });

    testWidgets('semantics: one node per point, x then y, tap selects', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = ChartKitSelectionController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(chart(controller: controller, pointLabel: (i) => 'pt $i')),
      );
      final nodes = find.semantics.byLabel(RegExp('^pt '));
      expect(nodes, findsNWidgets(4));
      // Read by x then y: (1,1)=1, (1,9)=3, (5,5)=2, (9,9)=0.
      final byRank = nodes.evaluate().toList()
        ..sort(
          (a, b) => (a.sortKey! as OrdinalSortKey).order.compareTo(
            (b.sortKey! as OrdinalSortKey).order,
          ),
        );
      expect(
        [for (final n in byRank) n.label],
        ['pt 1', 'pt 3', 'pt 2', 'pt 0'],
      );
      tester.semantics.tap(find.semantics.byLabel('pt 2'));
      await tester.pump();
      expect(controller.value, 2);
      handle.dispose();
    });

    testWidgets('no pointLabel, no point nodes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(chart()));
      expect(find.semantics.byLabel(RegExp('^pt ')), findsNothing);
      handle.dispose();
    });

    testWidgets('new data with the same content keeps the model', (
      tester,
    ) async {
      ChartKitScatterChart build() => ChartKitScatterChart(
        series: [
          _series([(1, 1), (2, 2)]),
        ],
      );
      await tester.pumpWidget(_host(build()));
      final first =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint &&
                          w.painter is ChartKitScatterPainter,
                    ),
                  )
                  .painter!
              as ChartKitScatterPainter;
      await tester.pumpWidget(_host(build()));
      final second =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint &&
                          w.painter is ChartKitScatterPainter,
                    ),
                  )
                  .painter!
              as ChartKitScatterPainter;
      expect(identical(first.model, second.model), isTrue);
    });
  });

  test('bubbleRadius is area-proportional between its ends', () {
    double r(double v) => ChartKitScatterStyle.bubbleRadius(
      v,
      min: 0,
      max: 100,
      minRadius: 2,
      maxRadius: 12,
    );
    expect(r(0), 2);
    expect(r(100), 12);
    expect(r(25), closeTo(7, 1e-9));
    expect(r(-5), 2);
    expect(r(500), 12);
  });
}
