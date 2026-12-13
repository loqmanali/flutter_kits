import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'chart_kit_dash.dart';
import 'chart_kit_radar_data_set.dart';
import 'chart_kit_radar_geometry.dart';

Paint _outline(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.round;

void _strokeSet(
  Canvas canvas,
  ChartKitRadarGeometry g,
  int index,
  double extra,
) {
  final d = g.dataSets[index];
  final paint = _outline(
    d.color,
    (d.strokeWidth ?? g.style.strokeWidth) + extra,
  );
  final v = g.vertices[index];
  if (d.dash == null || d.dash!.isEmpty) {
    canvas.drawPath(g.fills[index], paint);
  } else {
    canvas.drawPath(chartKitDashed([...v, v.first], d.dash!), paint);
  }
}

/// The static layer: grid, axes, titles and every data set at rest. It
/// repaints only when the geometry changes; a selection never reaches it.
final class ChartKitRadarPainter extends CustomPainter {
  ChartKitRadarPainter({
    required this.geometry,
    required this.gridColor,
    required this.titleColor,
  });

  /// Counts [paint] calls so a test can prove a selection leaves this layer be.
  @visibleForTesting
  static int paintCount = 0;

  final ChartKitRadarGeometry geometry;
  final Color gridColor;
  final Color titleColor;

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;
    final g = geometry;
    if (!g.isDrawable) return;
    canvas
      ..drawPath(g.rings, _outline(gridColor, g.style.gridWidth))
      ..drawPath(g.spokes, _outline(gridColor, g.style.axisWidth));
    for (final t in g.titleBoxes) {
      final tp = TextPainter(
        text: TextSpan(
          text: t.text,
          style: g.titleStyle.copyWith(color: titleColor),
        ),
        textDirection: g.textDirection,
        textScaler: g.textScaler,
        textWidthBasis: TextWidthBasis.longestLine,
      )..layout(maxWidth: t.layoutWidth);
      tp.paint(canvas, t.rect.topLeft);
      tp.dispose();
    }
    for (var i = 0; i < g.dataSets.length; i++) {
      final d = g.dataSets[i];
      if (d.fillOpacity > 0) {
        canvas.drawPath(
          g.fills[i],
          Paint()..color = d.color.withValues(alpha: d.fillOpacity),
        );
      }
      _strokeSet(canvas, g, i, 0);
    }
  }

  @override
  bool shouldRepaint(ChartKitRadarPainter old) =>
      old.geometry != geometry ||
      old.gridColor != gridColor ||
      old.titleColor != titleColor;
}

/// The selection layer: the selected data set's outline thickened and its
/// corners marked, the selected corner larger. Listens to [selection] itself.
final class ChartKitRadarSelectionPainter extends CustomPainter {
  ChartKitRadarSelectionPainter({
    required this.geometry,
    required this.selection,
    required this.ringColor,
  }) : super(repaint: selection);

  final ChartKitRadarGeometry geometry;
  final ValueListenable<ChartKitRadarSelection?> selection;

  /// The ring round every marked corner; the page colour.
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final s = selection.value;
    if (s == null || !g.isDrawable || s.dataSet >= g.dataSets.length) return;
    _strokeSet(canvas, g, s.dataSet, g.style.selectedStrokeBoost);
    final color = g.dataSets[s.dataSet].color;
    final vertices = g.vertices[s.dataSet];
    for (var i = 0; i < vertices.length; i++) {
      final r = i == s.vertex
          ? g.style.selectedVertexRadius
          : g.style.vertexRadius;
      canvas
        ..drawCircle(vertices[i], r, Paint()..color = color)
        ..drawCircle(
          vertices[i],
          r,
          _outline(ringColor, g.style.vertexRingWidth),
        );
    }
  }

  @override
  bool shouldRepaint(ChartKitRadarSelectionPainter old) =>
      old.geometry != geometry ||
      old.selection != selection ||
      old.ringColor != ringColor;
}
