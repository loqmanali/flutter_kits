import 'package:flutter/rendering.dart';

import 'chart_kit_dash.dart';
import 'chart_kit_look.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_stop.dart';

/// The selected stop: a rule through it, and its marks drawn larger, ringed
/// and haloed. [progress] (0..1) only scales a marker from 0.96 and fades it
/// in; where it stands never moves.
final class ChartKitSelectionPainter extends CustomPainter {
  const ChartKitSelectionPainter({
    required this.layout,
    required this.stop,
    required this.look,
    required this.fallbackColor,
    required this.surface,
    required this.cursorColor,
    required this.dark,
    this.progress = 1,
  });

  final ChartKitPlotLayout layout;
  final ChartKitStop stop;
  final ChartKitLook look;
  final Color fallbackColor;
  final Color surface;
  final Color cursorColor;
  final bool dark;
  final double progress;

  /// How far the selected marker reaches from its centre.
  static double reachOf(ChartKitLook look) =>
      look.selectedDotDiameter / 2 + look.selectedRing + look.selectedHalo;

  /// Radius of the selected dot itself.
  double get radius => look.selectedDotDiameter / 2 * (.96 + .04 * progress);

  Rect dotRect(ChartKitMark mark) =>
      Rect.fromCircle(center: layout.offsetOf(mark.point), radius: radius);

  Color _faded(Color c, double alpha) =>
      c.withValues(alpha: c.a * alpha * progress);

  @override
  void paint(Canvas canvas, Size size) {
    final x = layout.xOf(stop.x);
    final rule = [Offset(x, layout.plot.top), Offset(x, layout.plot.bottom)];
    canvas.drawPath(
      chartKitDashed(rule, look.cursorDash),
      Paint()
        ..color = _faded(cursorColor, look.cursorAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = look.cursorWidth,
    );
    final haloAlpha = dark
        ? look.selectedHaloAlphaDark
        : look.selectedHaloAlpha;
    for (final mark in stop.marks) {
      final o = layout.offsetOf(mark.point);
      final c = mark.color ?? fallbackColor;
      if (look.selectedHalo > 0) {
        canvas.drawCircle(
          o,
          radius + look.selectedRing + look.selectedHalo / 2,
          Paint()
            ..color = _faded(c, haloAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = look.selectedHalo,
        );
      }
      if (look.selectedRing > 0) {
        canvas.drawCircle(
          o,
          radius + look.selectedRing / 2,
          Paint()
            ..color = _faded(surface, 1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = look.selectedRing,
        );
      }
      if (mark.hollow) {
        canvas.drawCircle(o, radius, Paint()..color = _faded(surface, 1));
        canvas.drawCircle(
          o,
          radius - look.hollowBorder / 2,
          Paint()
            ..color = _faded(c, 1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = look.hollowBorder,
        );
      } else {
        canvas.drawCircle(o, radius, Paint()..color = _faded(c, 1));
      }
    }
  }

  @override
  bool shouldRepaint(ChartKitSelectionPainter old) =>
      !old.layout.sameGeometry(layout) ||
      old.stop != stop ||
      old.look != look ||
      old.progress != progress ||
      old.surface != surface ||
      old.cursorColor != cursorColor;
}
