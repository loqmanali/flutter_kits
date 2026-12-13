import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;

import 'chart_kit_plot_layout.dart';
import 'chart_kit_scatter_model.dart';
import 'chart_kit_scatter_shape.dart';
import 'chart_kit_scatter_style.dart';

/// The selected point, on its own layer: a translucent halo of its colour, a
/// ring of [surface], then the mark again on top.
final class ChartKitScatterSelectionPainter extends CustomPainter {
  const ChartKitScatterSelectionPainter({
    required this.model,
    required this.layout,
    required this.index,
    required this.style,
    required this.surface,
    this.progress = 1,
  });

  final ChartKitScatterModel model;
  final ChartKitPlotLayout layout;
  final int index;
  final ChartKitScatterStyle style;
  final Color surface;
  final double progress;

  /// How far the halo reaches from the selected point's centre.
  static double reachOf(ChartKitScatterStyle style, double radius) =>
      radius + style.selectedRing + style.selectedHalo;

  @override
  void paint(Canvas canvas, Size size) {
    final color = model.colors[index];
    final r = model.radii[index];
    final c = Offset(layout.xOf(model.xs[index]), layout.yOf(model.ys[index]));
    final shape = model.shapes[index];
    canvas.drawCircle(
      c,
      (r + style.selectedRing + style.selectedHalo) * progress,
      Paint()
        ..color = color.withValues(alpha: color.a * style.selectedHaloAlpha),
    );
    final ring = r + style.selectedRing;
    if (shape == ChartKitScatterShape.circle) {
      canvas.drawCircle(c, ring, Paint()..color = surface);
      canvas.drawCircle(c, r, Paint()..color = color);
    } else {
      canvas.drawPath(
        Path()..addPolygon(shape.vertices(c, ring), true),
        Paint()..color = surface,
      );
      canvas.drawPath(
        Path()..addPolygon(shape.vertices(c, r), true),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(ChartKitScatterSelectionPainter old) =>
      old.index != index ||
      !identical(old.model, model) ||
      !old.layout.sameGeometry(layout) ||
      old.progress != progress ||
      old.surface != surface;
}
