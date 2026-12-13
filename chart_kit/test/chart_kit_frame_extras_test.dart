import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support_frame.dart';

/// Records the canvas calls that matter to the grid layer.
final class _Canvas implements Canvas {
  final paths = <Rect>[];
  final rects = <Rect>[];
  final lines = <(Offset, Offset)>[];
  final order = <String>[];

  @override
  void drawPath(Path path, Paint paint) {
    paths.add(path.getBounds());
    order.add('path');
  }

  @override
  void drawRect(Rect rect, Paint paint) {
    rects.add(rect);
    order.add('rect');
  }

  @override
  void drawLine(Offset a, Offset b, Paint paint) {
    lines.add((a, b));
    order.add('line');
  }

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// The widths every layout is measured at (common phone widths).
const _widths = [360.0, 390.0, 412.0];

const _red = Color(0xFFCC0000);

ChartKitPlotLayout _layout(
  ChartKitAxes axes, {
  TextDirection direction = TextDirection.ltr,
  double maxX = 10,
  double width = 100,
}) => ChartKitPlotLayout(
  size: Size(width, 50),
  axes: axes,
  minX: 0,
  maxX: maxX,
  minY: 10,
  maxY: 30,
  direction: direction,
);

_Canvas _paint(ChartKitPlotLayout layout) {
  final c = _Canvas();
  ChartKitGridPainter(
    layout: layout,
    color: const Color(0xFF888888),
    width: 1,
    dash: const [],
  ).paint(c, layout.size);
  return c;
}

void main() {
  group('reference lines and bands', () {
    test('a horizontal line stands at its y across the plot', () {
      final c = _paint(
        _layout(
          const ChartKitAxes(
            annotations: ChartKitAnnotations(
              lines: [ChartKitReferenceLine.y(20, color: _red)],
            ),
          ),
        ),
      );
      // grid paths first (empty), then the line: y 20 of 10..30 is mid-height.
      expect(c.paths.last, const Rect.fromLTRB(0, 25, 100, 25));
    });

    test('a vertical line stands at its x down the plot', () {
      final c = _paint(
        _layout(
          const ChartKitAxes(
            annotations: ChartKitAnnotations(
              lines: [ChartKitReferenceLine.x(5, color: _red)],
            ),
          ),
        ),
      );
      expect(c.paths.last, const Rect.fromLTRB(50, 0, 50, 50));
    });

    test('a value outside the bounds is not drawn', () {
      final base = _paint(_layout(const ChartKitAxes())).paths.length;
      final c = _paint(
        _layout(
          const ChartKitAxes(
            annotations: ChartKitAnnotations(
              lines: [
                ChartKitReferenceLine.y(31, color: _red),
                ChartKitReferenceLine.y(9, color: _red),
                ChartKitReferenceLine.x(11, color: _red),
                ChartKitReferenceLine.x(-1, color: _red),
              ],
            ),
          ),
        ),
      );
      expect(c.paths.length, base);
    });

    for (final w in _widths) {
      test('a band fills its span first, clamped to the bounds '
          '(${w.toInt()} dp)', () {
        final c = _paint(
          _layout(
            const ChartKitAxes(
              annotations: ChartKitAnnotations(
                bands: [
                  ChartKitBand.y(15, 25, color: _red),
                  ChartKitBand.y(25, 99, color: _red),
                  ChartKitBand.y(40, 50, color: _red),
                  ChartKitBand.x(2, 4, color: _red),
                ],
              ),
            ),
            width: w,
          ),
        );
        final want = [
          Rect.fromLTRB(0, 12.5, w, 37.5),
          Rect.fromLTRB(0, 0, w, 12.5),
          Rect.fromLTRB(w * .2, 0, w * .4, 50),
        ];
        expect(c.rects, hasLength(want.length));
        for (var i = 0; i < want.length; i++) {
          expect(c.rects[i].left, closeTo(want[i].left, 1e-9));
          expect(c.rects[i].top, closeTo(want[i].top, 1e-9));
          expect(c.rects[i].right, closeTo(want[i].right, 1e-9));
          expect(c.rects[i].bottom, closeTo(want[i].bottom, 1e-9));
        }
        expect(c.order.first, 'rect');
      });
    }
  });

  group('reference-line labels', () {
    for (final w in _widths) {
      for (final dir in TextDirection.values) {
        for (final scale in [1.0, 1.6]) {
          testWidgets('labels stay inside the plot, clear of the figures '
              '(${w.toInt()} dp, $dir, x$scale)', (t) async {
            await t.pumpWidget(
              frameHost(
                width: w,
                dir: dir,
                scale: scale,
                frameChart(
                  frameAxes(
                    annotations: const ChartKitAnnotations(
                      lines: [
                        ChartKitReferenceLine.y(
                          30,
                          color: _red,
                          text: 'Upper limit',
                          placement: ChartKitLabelPlacement.start,
                        ),
                        ChartKitReferenceLine.y(
                          0,
                          color: _red,
                          text: 'Floor',
                          placement: ChartKitLabelPlacement.end,
                        ),
                        ChartKitReferenceLine.y(
                          15,
                          color: _red,
                          label: Text('Middle'),
                          placement: ChartKitLabelPlacement.above,
                        ),
                        ChartKitReferenceLine.x(
                          3,
                          color: _red,
                          text: 'Edge',
                          placement: ChartKitLabelPlacement.end,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            final plot = Rect.fromLTRB(40, 0, w, 184);
            final figures = [
              for (final f in find.byType(Text).evaluate())
                if (RegExp(r'^(\d+|d\d)$').hasMatch((f.widget as Text).data!))
                  t.getRect(find.byWidget(f.widget)),
            ];
            expect(figures, isNotEmpty);
            for (final text in ['Upper limit', 'Floor', 'Middle', 'Edge']) {
              final r = t.getRect(find.text(text));
              expect(
                plot.inflate(.01).contains(r.topLeft) &&
                    plot.inflate(.01).contains(r.bottomRight),
                isTrue,
                reason: '$text $r inside $plot',
              );
              for (final fig in figures) {
                expect(r.overlaps(fig), isFalse, reason: '$text over a figure');
              }
            }
          });
        }
      }
    }
  });

  group('grid extras', () {
    test('vertical grid by interval', () {
      final l = _layout(const ChartKitAxes(xGridInterval: 2.5));
      expect(l.xGridTicks, [0, 2.5, 5, 7.5, 10]);
      expect([for (final x in l.xGridTicks) l.xOf(x)], [0, 25, 50, 75, 100]);
      final c = _paint(l);
      expect(c.paths.first, const Rect.fromLTRB(0, 0, 100, 50));
    });

    test('vertical grid by predicate keeps the accepted values', () {
      final l = _layout(ChartKitAxes(showXGrid: (x) => x % 5 == 0));
      expect(l.xGridTicks, [0, 5, 10]);
      final both = _layout(
        ChartKitAxes(xGridInterval: 2, showXGrid: (x) => x > 5),
      );
      expect(both.xGridTicks, [6, 8, 10]);
    });

    test('horizontal grid by interval replaces the explicit ticks', () {
      final l = _layout(const ChartKitAxes(yGridInterval: 5, yValues: [11]));
      expect(l.yTicks, [10, 15, 20, 25, 30]);
      expect(_layout(const ChartKitAxes(yValues: [11])).yTicks, [11]);
      expect(_layout(const ChartKitAxes(yGridInterval: 0)).yTicks, isEmpty);
    });

    test('a pathological interval is capped, not unbounded', () {
      final l = _layout(const ChartKitAxes(xGridInterval: .0001));
      expect(l.xGridTicks.length, lessThanOrEqualTo(512));
    });

    for (final w in _widths) {
      test('border sides are logical: start is the right edge under RTL '
          '(${w.toInt()} dp)', () {
        final plot = _layout(const ChartKitAxes(), width: w).plot;
        for (final (dir, startIsLeft) in [
          (TextDirection.ltr, true),
          (TextDirection.rtl, false),
        ]) {
          final c = _paint(
            _layout(
              const ChartKitAxes(
                border: ChartKitBorder(start: true, top: true),
              ),
              direction: dir,
              width: w,
            ),
          );
          expect(c.lines, hasLength(2));
          expect(c.lines.first, (plot.topLeft, plot.topRight));
          expect(
            c.lines.last,
            startIsLeft
                ? (plot.topLeft, plot.bottomLeft)
                : (plot.topRight, plot.bottomRight),
          );
          final end = _paint(
            _layout(
              const ChartKitAxes(border: ChartKitBorder(end: true)),
              direction: dir,
              width: w,
            ),
          );
          expect(
            end.lines.single,
            startIsLeft
                ? (plot.topRight, plot.bottomRight)
                : (plot.topLeft, plot.bottomLeft),
          );
        }
        expect(_paint(_layout(const ChartKitAxes(), width: w)).lines, isEmpty);
      });
    }

    testWidgets(
      'clipToPlot clips the series to the plot rect, off by default',
      (t) async {
        await t.pumpWidget(frameHost(frameChart(frameAxes())));
        Finder clips() => find.descendant(
          of: find.byType(ChartKitLineChart),
          matching: find.byType(ClipRect),
        );
        expect(clips(), findsNothing);
        await t.pumpWidget(frameHost(frameChart(frameAxes(clip: true))));
        expect(clips(), findsOneWidget);
        final clip = t.widget<ClipRect>(clips()).clipper!;
        expect(
          clip.getClip(const Size(360, 208)),
          const Rect.fromLTRB(40, 0, 360, 184),
        );
      },
    );
  });

  group('value-axis side', () {
    test('yLabelsSide resolves against the ambient direction', () {
      bool atEnd(ChartKitAxes a, TextDirection d) =>
          _layout(a, direction: d).yAtEnd;
      const start = ChartKitAxes(yLabelsSide: ChartKitAxisSide.start);
      const end = ChartKitAxes(yLabelsSide: ChartKitAxisSide.end);
      expect(atEnd(start, TextDirection.ltr), isFalse);
      expect(atEnd(start, TextDirection.rtl), isTrue);
      expect(atEnd(end, TextDirection.ltr), isTrue);
      expect(atEnd(end, TextDirection.rtl), isFalse);
    });

    test('the physical field still works, and the side wins when set', () {
      const old = ChartKitAxes(yLabelsAtEnd: true);
      expect(_layout(old, direction: TextDirection.rtl).yAtEnd, isTrue);
      const both = ChartKitAxes(
        yLabelsAtEnd: true,
        yLabelsSide: ChartKitAxisSide.start,
      );
      expect(_layout(both).yAtEnd, isFalse);
    });

    testWidgets('the figures stand on the start side under RTL', (t) async {
      await t.pumpWidget(
        frameHost(
          dir: TextDirection.rtl,
          frameChart(frameAxes(side: ChartKitAxisSide.start)),
        ),
      );
      expect(t.getRect(find.text('20')).left, greaterThan(300));
    });
  });
}
