import 'package:chart_kit/chart_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget frameHost(
  Widget child, {
  double width = 360,
  TextDirection dir = TextDirection.ltr,
  double scale = 1,
}) => MaterialApp(
  builder: (context, app) => Directionality(textDirection: dir, child: app!),
  home: MediaQuery(
    data: MediaQueryData(
      size: Size(width, 400),
      disableAnimations: true,
      textScaler: TextScaler.linear(scale),
    ),
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: 208, child: child),
      ),
    ),
  ),
);

const frameTick = TextStyle(fontSize: 11);

ChartKitAxes frameAxes({
  ChartKitAnnotations? annotations,
  ChartKitAxisTitles? titles,
  bool clip = false,
  ChartKitAxisSide? side,
}) => ChartKitAxes(
  yValues: const [0, 10, 20, 30],
  yLabel: (context, v) => Text('${v.round()}', style: frameTick),
  yLabelWidth: 40,
  xLabelHeight: 24,
  xLabels: [
    for (var i = 0; i < 4; i++)
      ChartKitAxisLabel(i.toDouble(), Text('d$i', style: frameTick)),
  ],
  annotations: annotations,
  titles: titles,
  clipToPlot: clip,
  yLabelsSide: side,
);

ChartKitLineChart frameChart(ChartKitAxes axes) => ChartKitLineChart(
  series: [
    line([(0, 5), (1, 25), (2, 12), (3, 28)]),
  ],
  minY: 0,
  maxY: 30,
  axes: axes,
);
