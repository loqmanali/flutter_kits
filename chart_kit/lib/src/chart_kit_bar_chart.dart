import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'chart_kit_axes.dart';
import 'chart_kit_bar.dart';
import 'chart_kit_bar_group.dart';
import 'chart_kit_bar_stack.dart';
import 'chart_kit_bar_geometry.dart';
import 'chart_kit_bar_painter.dart';
import 'chart_kit_plot.dart';
import 'chart_kit_point.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_tooltip_style.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_touch.dart';

/// Equal bars in equal slots, one per entry of [bars], standing on [minY],
/// never animated. Bar i is centred on x = i, so [ChartKitAxes.xLabels] use
/// the bar's index. Fills the space it is given.
///
/// Optional, all off by default: a [baseline] other than [minY] (bars under
/// it grow down); [groups] (several rods per x, one stop each, with
/// `ChartKitTouch.itemIndex` naming the rod); [stacks] (segments piled on one
/// rod, positive up and negative down; `itemIndex` names the segment under
/// the pointer, in the order given). [bars] is ignored when either is
/// given; they cannot both be. [tooltipBuilder] and [pointLabel] get the
/// group or stack index.
final class ChartKitBarChart extends StatelessWidget {
  const ChartKitBarChart({
    required this.barWidth,
    this.bars = const [],
    this.groups,
    this.stacks,
    this.baseline,
    this.barSpace = 0,
    this.groupSpace,
    this.segmentGap = 0,
    required this.maxY,
    this.minY = 0,
    this.topRadius = 0,
    this.bottomRadius = 0,
    this.outlineWidth = 0,
    this.trackColor,
    this.axes = const ChartKitAxes(),
    this.tooltipBuilder,
    this.tooltipStyle = const ChartKitTooltipStyle(),
    this.onTouch,
    this.selectionController,
    this.onSelectionChanged,
    this.hoverSelects = true,
    this.hoverCursor = MouseCursor.defer,
    this.dragSelects = true,
    this.pointLabel,
    this.viewport,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
    super.key,
  });

  final List<ChartKitBar> bars;

  /// Zoom and pan: the window onto the data, driven from code (a
  /// [ChartKitViewportController]) and by the gestures below, all off by
  /// default. The bounds stay the whole data; see the README's viewport
  /// section for the one-finger rule between selecting and panning.
  final ChartKitViewportController? viewport;
  final ChartKitZoom zoom;
  final bool pan;
  final bool doubleTapReset;
  final List<ChartKitBarGroup>? groups;
  final List<ChartKitBarStack>? stacks;
  final double barWidth;

  /// The value bars stand on; null is [minY]. A bar's value above it grows up,
  /// below it grows down, and [topRadius] always rounds the end away from it.
  final double? baseline;

  /// Between the rods of a group, in px.
  final double barSpace;

  /// When set, rods of a group narrow until neighbouring groups are at least
  /// this far apart (px).
  final double? groupSpace;

  /// Between the segments of a stack, in px.
  final double segmentGap;
  final double minY;
  final double maxY;
  final double topRadius;
  final double bottomRadius;
  final double outlineWidth;

  /// When set, a bar-wide strip of this colour stands behind each bar, up to
  /// [maxY].
  final Color? trackColor;
  final ChartKitAxes axes;
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final ChartKitTooltipStyle tooltipStyle;

  /// Called with the index of the bar the finger lands on or moves to.
  final ValueChanged<int>? onTouch;

  /// Holds the selected stop from outside the chart: set it to show the
  /// marker and tooltip at a stop, null to clear. With a controller, lifting
  /// the finger no longer clears the selection (see [ChartKitSelectionController]).
  final ChartKitSelectionController? selectionController;

  /// Every selection event with its cause (see [ChartKitTouch]); [onTouch]
  /// keeps working beside it.
  final ValueChanged<ChartKitTouch>? onSelectionChanged;

  /// A mouse hovering the chart selects the stop under it (web, desktop).
  final bool hoverSelects;
  final MouseCursor hoverCursor;

  /// Horizontal drags select. Turn it off inside a horizontal `PageView` or
  /// scroll view so the parent wins the drag; taps still select.
  final bool dragSelects;

  /// What a screen reader says of bar [index] (see [ChartKitPlot.pointLabel]).
  final String Function(int index)? pointLabel;

  List<double>? get _xs => stacks != null
      ? [for (final s in stacks!) s.x]
      : groups != null
      ? [for (final g in groups!) g.x]
      : null;

  List<ChartKitStop> _stops() {
    if (stacks != null) {
      return [
        for (final s in stacks!)
          ChartKitStop(s.x, [
            for (final up in [true, false])
              if (_total(s, up) != 0)
                ChartKitMark(
                  ChartKitPoint(s.x, (baseline ?? minY) + _total(s, up)),
                ),
          ]),
      ];
    }
    if (groups != null) {
      return [
        for (final g in groups!)
          ChartKitStop(g.x, [
            for (final b in g.bars)
              if (b.value.isFinite) ChartKitMark(ChartKitPoint(g.x, b.value)),
          ]),
      ];
    }
    return [
      for (var i = 0; i < bars.length; i++)
        ChartKitStop(i.toDouble(), [
          ChartKitMark(ChartKitPoint(i.toDouble(), bars[i].value)),
        ]),
    ];
  }

  static double _total(ChartKitBarStack s, bool up) => s.segments.fold(
    0.0,
    (sum, g) => g.value.isFinite && (up ? g.value > 0 : g.value < 0)
        ? sum + g.value
        : sum,
  );

  @override
  Widget build(BuildContext context) {
    final xs = _xs;
    return ChartKitPlot(
      minX: xs == null ? -.5 : (xs.isEmpty ? -.5 : xs.reduce(math.min) - .5),
      maxX: xs == null
          ? bars.length - .5
          : (xs.isEmpty ? .5 : xs.reduce(math.max) + .5),
      minY: minY,
      maxY: maxY,
      axes: axes,
      contentPainter: (layout) => ChartKitBarPainter(
        bars: bars,
        layout: layout,
        barWidth: barWidth,
        topRadius: topRadius,
        bottomRadius: bottomRadius,
        outlineWidth: outlineWidth,
        trackColor: trackColor,
        baseline: baseline,
        groups: stacks == null ? groups : null,
        stacks: stacks,
        barSpace: barSpace,
        groupSpace: groupSpace,
        segmentGap: segmentGap,
      ),
      stops: _stops(),
      tooltipBuilder: tooltipBuilder,
      tooltipStyle: tooltipStyle,
      onTouch: onTouch,
      selection: selectionController,
      onSelectionChanged: onSelectionChanged,
      hoverSelects: hoverSelects,
      hoverCursor: hoverCursor,
      dragSelects: dragSelects,
      pointLabel: pointLabel,
      viewport: viewport,
      zoom: zoom,
      pan: pan,
      doubleTapReset: doubleTapReset,
      itemAt: stacks != null
          ? (layout, stop, at) => ChartKitBarGeometry(
              layout: layout,
              barWidth: barWidth,
              stacks: stacks,
              baseline: baseline,
              segmentGap: segmentGap,
            ).segmentAt(stop, at.dy)
          : groups == null
          ? null
          : (layout, stop, at) => ChartKitBarGeometry(
              layout: layout,
              barWidth: barWidth,
              groups: groups,
              barSpace: barSpace,
              groupSpace: groupSpace,
            ).itemAt(stop, at.dx),
    );
  }
}
