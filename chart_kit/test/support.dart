import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ChartKitLineSeries line(
  List<(double, double)> p, {
  double strokeWidth = 2,
  double dotRadius = 0,
}) => ChartKitLineSeries(
  points: [for (final (x, y) in p) ChartKitPoint(x, y)],
  color: const Color(0xFF000000),
  strokeWidth: strokeWidth,
  dotRadius: dotRadius,
);

ChartKitPlotLayout layoutOf(
  Size size, {
  ChartKitAxes axes = const ChartKitAxes(),
  double minX = 0,
  double maxX = 1,
  double minY = 0,
  double maxY = 1,
  double inset = 0,
}) => ChartKitPlotLayout(
  size: size,
  axes: axes,
  minX: minX,
  maxX: maxX,
  minY: minY,
  maxY: maxY,
  inset: inset,
);

const blue = Color(0xFF20419C);
const white = Color(0xFFFFFFFF);

ChartKitLineSeries pair(List<(double, double)> p, Color c) =>
    ChartKitLineSeries(
      points: [for (final (x, y) in p) ChartKitPoint(x, y)],
      color: c,
      strokeWidth: 3,
      dotRadius: 4,
    );

final upper = pair([(0, 130), (1, 140), (2, 120), (3, 135)], blue);
final lower = pair([(0, 80), (1, 90), (2, 78), (3, 85)], blue);

Widget host(Widget child, {double width = 360, bool still = true}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 400), disableAnimations: still),
        child: Scaffold(
          body: Center(
            child: SizedBox(width: width, height: 208, child: child),
          ),
        ),
      ),
    );

ChartKitLinePainter linePainter(WidgetTester t) =>
    t
            .widget<CustomPaint>(
              find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter is ChartKitLinePainter,
              ),
            )
            .painter!
        as ChartKitLinePainter;
