import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';

import 'chart_kit_bar.dart';
import 'chart_kit_bar_group.dart';
import 'chart_kit_bar_stack.dart';
import 'chart_kit_bar_geometry.dart';
import 'chart_kit_plot_layout.dart';

/// Paints bar i centred on x = i, standing on min y (or on [baseline]: a
/// value under it grows down). A [trackColor] draws a full-height strip
/// behind each bar, up to max y.
///
/// Given [groups] or [stacks] instead, it paints those at their own x (see
/// [ChartKitBarGeometry]). Bars that share a fill are then drawn as one path
/// per colour, so a thousand groups cost a handful of canvas calls.
final class ChartKitBarPainter extends CustomPainter {
  ChartKitBarPainter({
    required this.bars,
    required this.layout,
    required this.barWidth,
    this.topRadius = 0,
    this.bottomRadius = 0,
    this.outlineWidth = 0,
    this.trackColor,
    this.baseline,
    this.groups,
    this.stacks,
    this.barSpace = 0,
    this.groupSpace,
    this.segmentGap = 0,
  });

  final List<ChartKitBar> bars;
  final ChartKitPlotLayout layout;
  final double barWidth;
  final double topRadius;
  final double bottomRadius;
  final double outlineWidth;
  final Color? trackColor;
  final double? baseline;
  final List<ChartKitBarGroup>? groups;
  final List<ChartKitBarStack>? stacks;
  final double barSpace;
  final double? groupSpace;
  final double segmentGap;

  /// Every rectangle, measured once for this layout and reused by repaints.
  late final ChartKitBarGeometry geometry = ChartKitBarGeometry(
    layout: layout,
    barWidth: barWidth,
    bars: bars,
    groups: groups,
    stacks: stacks,
    baseline: baseline,
    topRadius: topRadius,
    bottomRadius: bottomRadius,
    barSpace: barSpace,
    groupSpace: groupSpace,
    segmentGap: segmentGap,
  );

  /// The rectangle of bar [index] drawn up to [value].
  RRect rectFor(int index, double value) {
    final x = layout.xOf(index.toDouble());
    final top = layout.yOf(value);
    return RRect.fromLTRBAndCorners(
      x - barWidth / 2,
      top,
      x + barWidth / 2,
      layout.yOf(layout.minY),
      topLeft: Radius.circular(topRadius),
      topRight: Radius.circular(topRadius),
      bottomLeft: Radius.circular(bottomRadius),
      bottomRight: Radius.circular(bottomRadius),
    );
  }

  bool get _batched => groups != null || stacks != null;

  void _fill(Canvas canvas, ChartKitBarRod rod) => canvas.drawRRect(
    rod.rect,
    Paint()
      ..color = rod.color
      ..shader = rod.gradient?.createShader(rod.rect.outerRect),
  );

  Paint _outline(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = outlineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final geo = geometry;
    final track = trackColor;
    if (_batched) return _paintBatched(canvas, geo);
    for (var g = geo.from; g < geo.to; g++) {
      if (track != null) {
        canvas.drawRRect(geo.trackOf(g), Paint()..color = track);
      }
      for (final rod in geo.rods[g]) {
        _fill(canvas, rod);
        final outline = rod.outline;
        if (outline != null && outlineWidth > 0) {
          canvas.drawRRect(rod.rect, _outline(outline));
        }
      }
    }
  }

  void _paintBatched(Canvas canvas, ChartKitBarGeometry geo) {
    final track = trackColor;
    if (track != null) {
      final strips = Path();
      for (var g = geo.from; g < geo.to; g++) {
        strips.addRRect(geo.trackOf(g));
      }
      canvas.drawPath(strips, Paint()..color = track);
    }
    final fills = <Color, Path>{};
    final edges = <Color, Path>{};
    for (final rods in geo.rods) {
      for (final rod in rods) {
        if (rod.gradient != null) {
          _fill(canvas, rod);
        } else {
          (fills[rod.color] ??= Path()).addRRect(rod.rect);
        }
        final outline = rod.outline;
        if (outline != null && outlineWidth > 0) {
          (edges[outline] ??= Path()).addRRect(rod.rect);
        }
      }
    }
    fills.forEach((c, p) => canvas.drawPath(p, Paint()..color = c));
    edges.forEach((c, p) => canvas.drawPath(p, _outline(c)));
  }

  @override
  bool shouldRepaint(ChartKitBarPainter old) =>
      !old.layout.sameGeometry(layout) ||
      !listEquals(old.bars, bars) ||
      !listEquals(old.groups, groups) ||
      !listEquals(old.stacks, stacks) ||
      old.barWidth != barWidth ||
      old.topRadius != topRadius ||
      old.bottomRadius != bottomRadius ||
      old.outlineWidth != outlineWidth ||
      old.trackColor != trackColor ||
      old.baseline != baseline ||
      old.barSpace != barSpace ||
      old.groupSpace != groupSpace ||
      old.segmentGap != segmentGap;
}
