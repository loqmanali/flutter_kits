import 'package:chart_kit/chart_kit.dart';
import 'package:chart_kit/src/chart_kit_pie_semantics.dart';
import 'package:chart_kit/src/chart_kit_radar_semantics.dart';
import 'package:chart_kit/src/chart_kit_scatter_semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget themed(Widget child, {ChartKitTheme? theme}) => MaterialApp(
  themeAnimationDuration: Duration.zero,
  theme: ThemeData(extensions: [?theme]),
  home: MediaQuery(
    data: const MediaQueryData(size: Size(300, 300), disableAnimations: true),
    child: Scaffold(
      body: Center(child: SizedBox(width: 300, height: 300, child: child)),
    ),
  ),
);

const _theme = ChartKitTheme(
  pieStyle: ChartKitPieStyle(semanticsReach: 31),
  radarStyle: ChartKitRadarStyle(semanticsReach: 33),
  scatterStyle: ChartKitScatterStyle(semanticsReach: 35),
  candleStyle: ChartKitCandleStyle(bodyWidth: 11),
);

void main() {
  const candle = ChartKitCandle(0, 5, 8, 2, 6);
  ChartKitCandleChart candles({ChartKitCandleStyle? style}) =>
      ChartKitCandleChart(
        candles: const [candle],
        upColor: const Color(0xFF00AA00),
        downColor: const Color(0xFFAA0000),
        style: style,
      );
  ChartKitCandleStyle drawnWith(WidgetTester t) =>
      (t
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) =>
                          w is CustomPaint &&
                          w.painter is ChartKitCandlePainter,
                    ),
                  )
                  .painter!
              as ChartKitCandlePainter)
          .style;

  testWidgets('a chart given no style reads the theme, then its defaults', (
    t,
  ) async {
    await t.pumpWidget(themed(candles()));
    expect(drawnWith(t).bodyWidth, 8);
    await t.pumpWidget(themed(candles(), theme: _theme));
    expect(drawnWith(t).bodyWidth, 11);
    await t.pumpWidget(
      themed(
        candles(style: const ChartKitCandleStyle(bodyWidth: 5)),
        theme: _theme,
      ),
    );
    expect(drawnWith(t).bodyWidth, 5);
  });

  testWidgets('pie, radar and scatter read their theme style too', (t) async {
    await t.pumpWidget(
      themed(
        ChartKitPieChart(
          sections: const [
            ChartKitPieSection(value: 1, color: Color(0xFF123456)),
          ],
          semanticsLabelOf: (i) => 'section',
        ),
        theme: _theme,
      ),
    );
    final pie = t.widget<ChartKitPieSemantics>(
      find.byType(ChartKitPieSemantics),
    );
    expect(pie.geometry.style.semanticsReach, 31);
    await t.pumpWidget(
      themed(
        ChartKitRadarChart(
          titles: const ['a', 'b', 'c'],
          dataSets: const [
            ChartKitRadarDataSet(values: [1, 2, 3], color: Color(0xFF123456)),
          ],
          semanticsLabelOf: (i) => 'set',
        ),
        theme: _theme,
      ),
    );
    final radar = t.widget<ChartKitRadarSemantics>(
      find.byType(ChartKitRadarSemantics),
    );
    expect(radar.geometry.style.semanticsReach, 33);
    await t.pumpWidget(
      themed(
        ChartKitScatterChart(
          series: const [
            ChartKitScatterSeries(
              color: Color(0xFF123456),
              radius: 3,
              points: [ChartKitScatterPoint(1, 1), ChartKitScatterPoint(2, 2)],
            ),
          ],
          pointLabel: (i) => 'point',
        ),
        theme: _theme,
      ),
    );
    final scatter = t.widget<ChartKitScatterSemantics>(
      find.byType(ChartKitScatterSemantics),
    );
    expect(scatter.reach, 35);
  });

  test('copyWith keeps and replaces; lerp switches at the half', () {
    const other = ChartKitTheme(pieStyle: ChartKitPieStyle(gap: 9));
    final both = _theme.copyWith(pieStyle: other.pieStyle);
    expect(both.pieStyle!.gap, 9);
    expect(both.candleStyle!.bodyWidth, 11);
    expect(_theme.lerp(other, .25).candleStyle!.bodyWidth, 11);
    expect(_theme.lerp(other, .75).candleStyle, isNull);
    expect(_theme.lerp(other, .75).pieStyle!.gap, 9);
  });

  testWidgets('a scatter keeps the axis figures out of semantics when it '
      'names its points', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      themed(
        ChartKitScatterChart(
          series: const [
            ChartKitScatterSeries(
              color: Color(0xFF123456),
              radius: 3,
              points: [ChartKitScatterPoint(1, 1), ChartKitScatterPoint(2, 2)],
            ),
          ],
          axes: ChartKitAxes(
            yValues: const [1, 2],
            yLabel: (c, v) => Text('fig${v.round()}'),
            yLabelWidth: 30,
          ),
          pointLabel: (i) => 'point $i',
        ),
      ),
    );
    expect(find.bySemanticsLabel('point 0'), findsOneWidget);
    expect(find.bySemanticsLabel('fig1'), findsNothing);
    handle.dispose();
  });
}
