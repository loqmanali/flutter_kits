import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chart_kit/src/chart_kit_axes.dart';
import 'package:chart_kit/src/chart_kit_candle_data.dart';
import 'package:chart_kit/src/chart_kit_candle_chart.dart';
import 'package:chart_kit/src/chart_kit_candle_highlight.dart';
import 'package:chart_kit/src/chart_kit_candle_painter.dart';
import 'package:chart_kit/src/chart_kit_candle_style.dart';
import 'package:chart_kit/src/chart_kit_plot_layout.dart';
import 'package:chart_kit/src/chart_kit_touch.dart';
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

const _up = Color(0xFF22AA44);
const _down = Color(0xFFCC2222);
const _size = Size(200, 100);

ChartKitPlotLayout _layout(Size size, {double maxX = 10, double inset = 0}) =>
    ChartKitPlotLayout(
      size: size,
      axes: const ChartKitAxes(),
      minX: 0,
      maxX: maxX,
      minY: 0,
      maxY: 100,
      inset: inset,
    );

ChartKitCandlePainter _painter(
  List<ChartKitCandle> candles, {
  ChartKitCandleStyle style = const ChartKitCandleStyle(),
  double minGap = double.infinity,
}) => ChartKitCandlePainter(
  candles: candles,
  layout: _layout(_size),
  style: style,
  upColor: _up,
  downColor: _down,
  minGap: minGap,
);

_Recording _paint(ChartKitCandlePainter p) {
  final canvas = _Recording();
  p.paint(canvas as Canvas, _size);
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
  group('geometry', () {
    const up = ChartKitCandle(5, 20, 80, 10, 60);
    const down = ChartKitCandle(5, 60, 80, 10, 20);

    test('an up candle: body from open to close, wick to the extremes', () {
      final p = _painter([up]);
      // x = 100; y runs 100 at value 0 to 0 at value 100.
      expect(p.bodyRect(0), const Rect.fromLTRB(96, 40, 104, 80));
      expect(p.wickYs(0), [20, 40, 80, 90]);
      expect(up.isUp, isTrue);
    });

    test('a down candle has the same body, drawn in the down colour', () {
      final p = _painter([down]);
      expect(p.bodyRect(0), const Rect.fromLTRB(96, 40, 104, 80));
      expect(p.wickYs(0), [20, 40, 80, 90]);
      expect(down.isUp, isFalse);
      final canvas = _paint(p);
      expect(canvas.count('drawPath'), 1);
      final paint = canvas.calls.first.$2[1] as Paint;
      expect(paint.color.toARGB32(), _down.toARGB32());
    });

    test('a flat candle is a line the width of the body', () {
      const flat = ChartKitCandle(5, 50, 70, 30, 50);
      final p = _painter([flat]);
      expect(p.bodyRect(0).height, 0);
      final canvas = _paint(p);
      expect(canvas.count('drawPath'), 0);
      expect(canvas.count('drawRawPoints'), 1);
      final xy = canvas.calls.single.$2[1] as Float32List;
      // upper wick, lower wick, then the body-wide line at y = 50.
      expect(xy, [100, 30, 100, 50, 100, 50, 100, 70, 96, 50, 104, 50]);
    });

    test('a body narrows to what its neighbours leave, never under min', () {
      // 10 units over 200 px: a gap of 0.5 is 10 px, 80 % of it is 8 px.
      expect(
        ChartKitCandlePainter.bodyWidthOf(
          _layout(_size),
          const ChartKitCandleStyle(bodyWidth: 12),
          0.5,
        ),
        8,
      );
      expect(
        ChartKitCandlePainter.bodyWidthOf(
          _layout(_size),
          const ChartKitCandleStyle(),
          .01,
        ),
        1,
      );
    });

    test('invalid data asserts; unchecked data is drawn clamped', () {
      expect(() => ChartKitCandle(1, 10, 5, 1, 7), throwsAssertionError);
      expect(() => ChartKitCandle(1, 10, 12, 11, 7), throwsAssertionError);
      expect(
        () => ChartKitCandle(1, double.nan, 5, 1, 2),
        throwsAssertionError,
      );
      const bad = ChartKitCandle.unchecked(5, 20, 40, 30, 60);
      expect(bad.top, 60);
      expect(bad.bottom, 20);
      final p = _painter([bad]);
      expect(p.wickYs(0), isEmpty);
      expect(p.bodyRect(0).top, 40);
      expect(
        _paint(
          _painter([const ChartKitCandle.unchecked(5, double.nan, 1, 1, 1)]),
        ).calls,
        isEmpty,
      );
    });
  });

  group('painting', () {
    List<ChartKitCandle> many(int n) => [
      for (var i = 0; i < n; i++)
        ChartKitCandle(
          i / n * 10,
          i.isEven ? 30 : 60,
          80,
          10,
          i.isEven ? 60 : 30,
        ),
    ];

    test('2000 candles: four canvas calls at most', () {
      final canvas = _paint(_painter(many(2000), minGap: .005));
      expect(canvas.calls.length, 4);
      expect(canvas.count('drawPath'), 2);
      expect(canvas.count('drawRawPoints'), 2);
      expect(canvas.count('drawRect'), 0);
      final wicks = canvas.calls.last.$2[1] as Float32List;
      expect(wicks.length, 1000 * 8);
    });

    test('only the colours present are drawn', () {
      expect(_paint(_painter([many(2).first])).calls.length, 2);
    });

    test('hollow up candles are an outline inside the body', () {
      const style = ChartKitCandleStyle(hollowUp: true, hollowBorder: 2);
      final canvas = _paint(
        _painter([const ChartKitCandle(5, 20, 80, 10, 60)], style: style),
      );
      final path = canvas.calls.first.$2[0] as Path;
      final paint = canvas.calls.first.$2[1] as Paint;
      expect(paint.style, ui.PaintingStyle.stroke);
      expect(paint.strokeWidth, 2);
      // The stroke's own half width keeps the outer edge on the body.
      expect(path.getBounds(), const Rect.fromLTRB(97, 41, 103, 79));
    });

    test('shouldRepaint: new candles or geometry, not the same ones', () {
      final list = many(3);
      expect(_painter(list).shouldRepaint(_painter(list)), isFalse);
      expect(_painter(list).shouldRepaint(_painter(many(3))), isTrue);
    });
  });

  group('widget', () {
    final candles = [
      for (var i = 0; i < 5; i++)
        ChartKitCandle(i.toDouble(), 20 + i * 5, 90, 10, 30 + i * 4),
    ];
    Offset at(int i) => Offset(
      _layout(const Size(360, 240), maxX: 4, inset: 4).xOf(i.toDouble()),
      120,
    );

    testWidgets(
      'a tap selects the candle nearest in x, highlight and tooltip',
      (tester) async {
        final taps = <int>[];
        await tester.pumpWidget(
          _host(
            ChartKitCandleChart(
              candles: candles,
              upColor: _up,
              downColor: _down,
              minY: 0,
              maxY: 100,
              onTouch: taps.add,
              tooltipBuilder: (_, i) => Text('tip $i'),
            ),
          ),
        );
        final origin = tester.getTopLeft(find.byType(ChartKitCandleChart));
        final finger = await tester.startGesture(
          origin + at(3) + const Offset(5, 0),
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(taps, [3]);
        expect(find.text('tip 3'), findsOneWidget);
        final highlight =
            tester
                    .widget<CustomPaint>(
                      find.byWidgetPredicate(
                        (w) =>
                            w is CustomPaint &&
                            w.painter is ChartKitCandleHighlightPainter,
                      ),
                    )
                    .painter!
                as ChartKitCandleHighlightPainter;
        expect(highlight.x, 3);
        expect(highlight.rect.width, 8 + 2 * 3);
        expect(highlight.rect.height, 240);
        await finger.up();
        await tester.pump();
        expect(find.text('tip 3'), findsNothing);
      },
    );

    testWidgets('semantics: a node per candle, tap selects', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ChartKitSelectionController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          ChartKitCandleChart(
            candles: candles,
            upColor: _up,
            downColor: _down,
            selectionController: controller,
            pointLabel: (i) => 'candle $i',
          ),
        ),
      );
      final nodes = find.semantics.byLabel(RegExp('^candle '));
      expect(nodes, findsNWidgets(5));
      final order = nodes.evaluate().toList()
        ..sort(
          (a, b) => (a.sortKey! as OrdinalSortKey).order.compareTo(
            (b.sortKey! as OrdinalSortKey).order,
          ),
        );
      expect(
        [for (final n in order) n.label],
        [for (var i = 0; i < 5; i++) 'candle $i'],
      );
      tester.semantics.tap(find.semantics.byLabel('candle 2'));
      await tester.pump();
      expect(controller.value, 2);
      handle.dispose();
    });
  });
}
