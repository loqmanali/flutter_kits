import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'chart_kit_pie_geometry.dart';
import 'chart_kit_pie_labels.dart';

void _fill(Canvas canvas, ChartKitPieGeometry g, Path path, Color color) {
  final fill = Paint()..color = color;
  canvas.drawPath(path, fill);
  final r = g.rounding;
  if (r > 0) {
    canvas.drawPath(
      path,
      fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 2
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

void _paintText(
  Canvas canvas,
  ChartKitPieGeometry g,
  ChartKitPieLabel label,
  Color labelColor,
) {
  final tp = TextPainter(
    text: TextSpan(
      text: label.text,
      style: g.labelStyle.copyWith(color: label.color ?? labelColor),
    ),
    textAlign: label.textAlign,
    textDirection: g.textDirection,
    textScaler: g.textScaler,
    textWidthBasis: TextWidthBasis.longestLine,
  )..layout(maxWidth: label.layoutWidth);
  tp.paint(canvas, label.rect.topLeft);
  tp.dispose();
}

/// The static layer: every section at rest, then the labels and their
/// leaders. It repaints only when the geometry changes; a selection never
/// reaches it.
final class ChartKitPieSectionsPainter extends CustomPainter {
  ChartKitPieSectionsPainter({
    required this.geometry,
    required this.leaderColor,
    required this.labelColor,
  });

  /// Counts [paint] calls so a test can prove a selection leaves this layer be.
  @visibleForTesting
  static int paintCount = 0;

  final ChartKitPieGeometry geometry;
  final Color leaderColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;
    final g = geometry;
    for (var i = 0; i < g.arcs.length; i++) {
      _fill(canvas, g, g.paths[i], g.arcs[i].section.color);
    }
    final line = Paint()
      ..color = leaderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.style.leaderWidth;
    for (final label in g.labels) {
      if (label.leader.length > 1) {
        canvas.drawPath(Path()..addPolygon(label.leader, false), line);
      }
      _paintText(canvas, g, label, labelColor);
    }
  }

  @override
  bool shouldRepaint(ChartKitPieSectionsPainter old) =>
      old.geometry != geometry ||
      old.leaderColor != leaderColor ||
      old.labelColor != labelColor;
}

/// The selection layer: the selected section again, its outer radius grown,
/// over the static one. Listens to [selection] itself, so a touch repaints
/// this layer and rebuilds nothing.
final class ChartKitPieSelectionPainter extends CustomPainter {
  ChartKitPieSelectionPainter({
    required this.geometry,
    required this.selection,
    required this.labelColor,
  }) : super(repaint: selection);

  final ChartKitPieGeometry geometry;
  final ValueListenable<int?> selection;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final index = selection.value;
    final arc = index == null ? null : geometry.arcOf(index);
    if (arc == null) return;
    _fill(
      canvas,
      geometry,
      geometry.pathOf(arc, grow: geometry.style.selectedGrow),
      arc.section.color,
    );
    // The grown section covers its own inside label; write it again.
    for (final label in geometry.labels) {
      if (label.index == index && label.leader.isEmpty) {
        _paintText(canvas, geometry, label, labelColor);
      }
    }
  }

  @override
  bool shouldRepaint(ChartKitPieSelectionPainter old) =>
      old.geometry != geometry ||
      old.selection != selection ||
      old.labelColor != labelColor;
}
