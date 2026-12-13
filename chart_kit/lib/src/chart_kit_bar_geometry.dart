import 'dart:math' as math;
import 'dart:ui' show Color, Radius, RRect;

import 'package:flutter/painting.dart' show Gradient;

import 'chart_kit_bar.dart';
import 'chart_kit_bar_group.dart';
import 'chart_kit_bar_stack.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_window.dart';

/// One rectangle to fill: a rod of a group, or one segment of a stack.
final class ChartKitBarRod {
  const ChartKitBarRod({
    required this.rect,
    required this.color,
    required this.group,
    required this.item,
    this.gradient,
    this.outline,
  });
  final RRect rect;
  final Color color;
  final Gradient? gradient;
  final Color? outline;

  /// The group (stop) it belongs to, and its index inside it.
  final int group;
  final int item;
}

/// Where every bar stands in [layout]: one pass over the data, kept by the
/// painter so a repaint at the same layout measures nothing again.
///
/// Bars (or the rods of a group) stand on [baseline] (null: the layout's min
/// y, where a value at or under it draws nothing); a value above it grows
/// up, below it down. [topRadius] rounds the end away from the baseline,
/// [bottomRadius] the end on it. Rods of a group sit [barSpace] apart; with
/// [groupSpace] they narrow until neighbouring groups are that far apart. A
/// stack's segments leave [segmentGap] between them, and only its outer ends
/// are rounded.
final class ChartKitBarGeometry {
  ChartKitBarGeometry({
    required this.layout,
    required this.barWidth,
    this.bars = const [],
    this.groups,
    this.stacks,
    this.baseline,
    this.topRadius = 0,
    this.bottomRadius = 0,
    this.barSpace = 0,
    this.groupSpace,
    this.segmentGap = 0,
  }) {
    final xs = [
      if (stacks != null)
        for (final s in stacks!) s.x
      else if (groups != null)
        for (final g in groups!) g.x
      else
        for (var i = 0; i < bars.length; i++) i.toDouble(),
    ];
    for (var g = 0; g < xs.length; g++) {
      counts.add(groups != null && stacks == null ? groups![g].bars.length : 1);
    }
    ascending = stacks != null
        ? chartKitAscending(stacks!, (s) => s.x)
        : groups != null
        ? chartKitAscending(groups!, (g) => g.x)
        : true;
    // A zoomed window builds the rods of the groups inside it (and one
    // beside) only; [rods] holds nothing for the rest.
    final w = layout.windowed && ascending
        ? chartKitWindowOf(xs.length, (i) => xs[i], layout.minX, layout.maxX)
        : null;
    from = w?.start ?? 0;
    to = w?.end ?? xs.length;
    rodWidth = _rodWidth(xs);
    for (var g = 0; g < xs.length; g++) {
      final w = counts[g] * rodWidth + (counts[g] - 1) * barSpace;
      final cx = layout.xOf(xs[g]);
      groupLeft.add(cx - w / 2);
      groupRight.add(cx + w / 2);
    }
  }

  final List<ChartKitBar> bars;
  final List<ChartKitBarGroup>? groups;
  final List<ChartKitBarStack>? stacks;
  final ChartKitPlotLayout layout;
  final double barWidth;
  final double? baseline;
  final double topRadius;
  final double bottomRadius;
  final double barSpace;
  final double? groupSpace;
  final double segmentGap;

  /// Whether the groups' x run in ascending order.
  late final bool ascending;

  /// The groups `[from, to)` that [rods] builds; every group unless the
  /// layout is a zoomed window.
  late final int from;
  late final int to;

  /// Width of one rod after [groupSpace] has narrowed it.
  late final double rodWidth;

  /// Per group: the group's own left and right edges, and how many rod slots
  /// it has (drawn or not). Cheap; [rods] is built only when asked.
  final groupLeft = <double>[];
  final groupRight = <double>[];
  final counts = <int>[];

  /// Per group: the rods that draw something (built on first use).
  late final List<List<ChartKitBarRod>> rods = [
    for (var g = 0; g < counts.length; g++)
      if (g >= from && g < to) _build(g) else const [],
  ];

  List<ChartKitBarRod> _build(int g) {
    final rods = <ChartKitBarRod>[];
    final stacks = this.stacks;
    if (stacks != null) {
      _stack(rods, g, stacks[g], groupLeft[g], groupRight[g]);
    } else {
      final list = groups != null ? groups![g].bars : [bars[g]];
      for (var j = 0; j < list.length; j++) {
        _rod(rods, g, j, list[j], groupLeft[g], groupRight[g]);
      }
    }
    return rods;
  }

  double get _base => baseline ?? layout.minY;

  double _rodWidth(List<double> xs) {
    final space = groupSpace;
    if (space == null || xs.length < 2) return barWidth;
    final px = [for (final x in xs) layout.xOf(x)];
    if (!ascending) px.sort();
    var slot = double.infinity;
    for (var i = 1; i < px.length; i++) {
      slot = math.min(slot, px[i] - px[i - 1]);
    }
    final n = math.max(1, counts.reduce(math.max));
    final room = (slot - space - (n - 1) * barSpace) / n;
    return math.max(1, math.min(barWidth, room));
  }

  RRect _rr(
    double left,
    double right,
    double top,
    double bottom,
    double topR,
    double bottomR,
  ) => RRect.fromLTRBAndCorners(
    left,
    top,
    right,
    bottom,
    topLeft: Radius.circular(topR),
    topRight: Radius.circular(topR),
    bottomLeft: Radius.circular(bottomR),
    bottomRight: Radius.circular(bottomR),
  );

  /// The track behind group [g]: its full width, from min y to max y.
  RRect trackOf(int g) => _rr(
    groupLeft[g],
    groupRight[g],
    layout.yOf(layout.maxY),
    layout.yOf(layout.minY),
    topRadius,
    bottomRadius,
  );

  bool _drawable(double v) =>
      v.isFinite && (baseline == null ? v > layout.minY : v != _base);

  void _rod(
    List<ChartKitBarRod> out,
    int g,
    int j,
    ChartKitBar bar,
    double gLeft,
    double gRight,
  ) {
    if (!_drawable(bar.value)) return;
    final n = counts[g];
    final left = gLeft + j * (rodWidth + barSpace);
    final right = gRight - (n - 1 - j) * (rodWidth + barSpace);
    final up = bar.value > _base;
    final end = layout.yOf(bar.value), start = layout.yOf(_base);
    out.add(
      ChartKitBarRod(
        rect: up
            ? _rr(left, right, end, start, topRadius, bottomRadius)
            : _rr(left, right, start, end, bottomRadius, topRadius),
        color: bar.color,
        gradient: bar.gradient,
        outline: bar.outlineColor,
        group: g,
        item: j,
      ),
    );
  }

  void _stack(
    List<ChartKitBarRod> out,
    int g,
    ChartKitBarStack stack,
    double left,
    double right,
  ) {
    for (final up in [true, false]) {
      var reach = 0.0;
      final drawn = <(double, double, int)>[]; // far y, near y, segment
      for (var j = 0; j < stack.segments.length; j++) {
        final v = stack.segments[j].value;
        if (!v.isFinite || (up ? v <= 0 : v >= 0)) continue;
        final near = layout.yOf(_base + reach);
        reach += v;
        final far = layout.yOf(_base + reach);
        final gap = drawn.isEmpty ? 0 : segmentGap;
        final nearEdge = up ? near - gap : near + gap;
        if (up ? nearEdge - far > 0 : far - nearEdge > 0) {
          drawn.add((far, nearEdge, j));
        }
      }
      for (var k = 0; k < drawn.length; k++) {
        final (far, near, j) = drawn[k];
        final outer = k == drawn.length - 1 ? topRadius : 0.0;
        final inner = k == 0 ? bottomRadius : 0.0;
        final seg = stack.segments[j];
        out.add(
          ChartKitBarRod(
            rect: up
                ? _rr(left, right, far, near, outer, inner)
                : _rr(left, right, near, far, inner, outer),
            color: seg.color,
            gradient: seg.gradient,
            group: g,
            item: j,
          ),
        );
      }
    }
  }

  /// The rod slot of group [g] nearest [dx].
  int? itemAt(int g, double dx) {
    if (counts[g] == 0) return null;
    final step = rodWidth + barSpace;
    final j = ((dx - groupLeft[g] - rodWidth / 2) / step).round();
    return j.clamp(0, counts[g] - 1);
  }

  /// The segment (its index in the stack's own order) of stack [g] that
  /// height [dy] is level with, or null above, below or between them.
  int? segmentAt(int g, double dy) {
    final half = segmentGap / 2;
    for (final rod in _build(g)) {
      if (dy >= rod.rect.top - half && dy <= rod.rect.bottom + half) {
        return rod.item;
      }
    }
    return null;
  }
}
