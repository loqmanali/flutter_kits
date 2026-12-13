import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'chart_kit_appearance.dart';
import 'chart_kit_axes.dart';
import 'chart_kit_between_area.dart';
import 'chart_kit_day_strip.dart';
import 'chart_kit_line_painter.dart';
import 'chart_kit_line_series.dart';
import 'chart_kit_line_shape.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot.dart';
import 'chart_kit_selection_painter.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_stops.dart';
import 'chart_kit_theme.dart';
import 'chart_kit_tooltip_style.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_touch.dart';

/// Line chart (straight segments unless a series asks for another
/// [ChartKitLineShape]) in one of the [ChartKitAppearance] looks.
/// Fills the space it is given. X is time, so it is always drawn left to
/// right.
///
/// Touching selects a stop across every series: one x, with the marks of
/// each series standing there ([tooltipBuilder] and [onTouch] get the stop's
/// index). With one series the stops are its points; with several they are
/// the distinct x values, in order.
///
/// The look sets line widths, dashes and dots; colours are the caller's, one
/// per series (the kit holds none). [dayButtons] adds the stage strip under
/// the plot; touching the plot and tapping a button select the same stop.
final class ChartKitLineChart extends StatefulWidget {
  const ChartKitLineChart({
    required this.series,
    this.minX,
    this.maxX,
    this.minY,
    this.maxY,
    this.inset,
    this.axes = const ChartKitAxes(),
    this.appearance = ChartKitAppearance.classic,
    this.showSelectionMarker = false,
    this.tooltipBuilder,
    this.tooltipStyle = const ChartKitTooltipStyle(),
    this.onTouch,
    this.surfaceColor,
    this.cursorColor,
    this.motion = ChartKitMotion.none,
    this.dayButtons = const [],
    this.dayFill,
    this.daySelectedFill,
    this.selectionController,
    this.onSelectionChanged,
    this.hoverSelects = true,
    this.hoverCursor = MouseCursor.defer,
    this.dragSelects = true,
    this.pointLabel,
    this.betweenAreas = const [],
    this.viewport,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
    super.key,
  });

  final List<ChartKitLineSeries> series;

  /// Zoom and pan: the window onto the data, driven from code (a
  /// [ChartKitViewportController]) and by the gestures below, all off by
  /// default. The bounds stay the whole data; see the README's viewport
  /// section for the one-finger rule between selecting and panning.
  final ChartKitViewportController? viewport;
  final ChartKitZoom zoom;
  final bool pan;
  final bool doubleTapReset;

  /// Ground drawn between two of the [series], behind the lines.
  final List<ChartKitBetweenArea> betweenAreas;

  /// Bounds; null fits the data.
  final double? minX;
  final double? maxX;
  final double? minY;
  final double? maxY;

  /// How far the data area is pulled in from the plot's edge; null leaves
  /// room for the widest stroke, dot and selection marker.
  final double? inset;
  final ChartKitAxes axes;
  final ChartKitAppearance appearance;

  /// Draws the selected stop's rule and enlarged marks. Always on for the
  /// looks that hold their selection and for hairline.
  final bool showSelectionMarker;
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final ChartKitTooltipStyle tooltipStyle;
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

  /// Ring and hollow-dot colour; null is `ColorScheme.surface`. The stage's
  /// is its card colour.
  final Color? surfaceColor;
  final Color? cursorColor;
  final ChartKitMotion motion;
  final List<ChartKitStripButton> dayButtons;
  final Color? dayFill;
  final Color? daySelectedFill;

  /// What a screen reader says of stop [index] (see [ChartKitPlot.pointLabel]).
  /// Ignored when [dayButtons] are given: their own labels then carry it.
  final String Function(int index)? pointLabel;

  @override
  State<ChartKitLineChart> createState() => _ChartKitLineChartState();
}

/// Points past which the series layer is hinted to the engine as complex.
const _complexAfter = 500;

final class _ChartKitLineChartState extends State<ChartKitLineChart> {
  final _own = ValueNotifier<int?>(null);

  ValueNotifier<int?> get _selection => widget.selectionController ?? _own;

  // What the last build worked out, kept while the series stay equal: the
  // stops (O(n log n) to make), the data bounds, and a version that moves
  // only when the points do, so an equal rebuild neither remounts the
  // drawing nor fades it in again.
  List<ChartKitLineSeries> _resolved = const [];
  List<ChartKitStop> _stops = const [];
  int _version = 0;
  double _minX = 0, _maxX = 1, _minY = 0, _maxY = 1;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _remember(List<ChartKitLineSeries> resolved) {
    final samePoints =
        resolved.length == _resolved.length &&
        [
          for (var i = 0; i < resolved.length; i++)
            listEquals(resolved[i].points, _resolved[i].points),
        ].every((same) => same);
    if (!samePoints) {
      _version++;
      var minX = double.infinity, minY = double.infinity;
      var maxX = double.negativeInfinity, maxY = double.negativeInfinity;
      for (final s in resolved) {
        for (final p in s.points) {
          if (p.isGap) continue;
          if (p.x < minX) minX = p.x;
          if (p.x > maxX) maxX = p.x;
          if (p.y < minY) minY = p.y;
          if (p.y > maxY) maxY = p.y;
        }
      }
      final empty = minX == double.infinity;
      _minX = empty ? 0 : minX;
      _maxX = empty ? 1 : maxX;
      _minY = empty ? 0 : minY;
      _maxY = empty ? 1 : maxY;
    }
    if (!samePoints || !listEquals(resolved, _resolved)) {
      _stops = chartKitStopsOf(resolved);
    }
    _resolved = resolved;
  }

  void _select(int stop) {
    if (stop == _selection.value) return;
    _selection.value = stop;
    widget.onTouch?.call(stop);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final geometry = ChartKitTheme.of(context);
    final appearance = widget.appearance;
    final look = geometry.look(appearance);
    final surface = widget.surfaceColor ?? scheme.surface;
    final dense = widget.series.any((s) => s.points.length > look.denseAfter);
    final resolved = [
      for (final (i, s) in widget.series.indexed)
        s.resolved(
          color: scheme.primary,
          strokeWidth: geometry.strokeWidth,
          look: look,
          index: i,
          surface: surface,
          dense: dense,
        ),
    ];
    _remember(resolved);
    final stops = _stops;
    final marker =
        widget.showSelectionMarker || appearance != ChartKitAppearance.classic;
    final reach = [
      0.0,
      for (final s in resolved) s.reach,
      if (marker) ChartKitSelectionPainter.reachOf(look),
    ].reduce((a, b) => a > b ? a : b);
    final plot = ChartKitPlot(
      minX: widget.minX ?? _minX,
      maxX: widget.maxX ?? _maxX,
      minY: widget.minY ?? _minY,
      maxY: widget.maxY ?? _maxY,
      axes: widget.axes,
      inset: widget.inset ?? (resolved.isEmpty ? 0 : reach),
      contentPainter: (layout) => ChartKitLinePainter(
        series: resolved,
        layout: layout,
        betweenAreas: widget.betweenAreas,
      ),
      stops: stops,
      appearance: appearance,
      showMarker: marker,
      tooltipBuilder: widget.tooltipBuilder,
      tooltipStyle: widget.tooltipStyle,
      onTouch: widget.onTouch,
      onSelectionChanged: widget.onSelectionChanged,
      hoverSelects: widget.hoverSelects,
      hoverCursor: widget.hoverCursor,
      dragSelects: widget.dragSelects,
      selection: _selection,
      surfaceColor: widget.surfaceColor,
      cursorColor: widget.cursorColor,
      motion: widget.motion,
      pointLabel: widget.dayButtons.isEmpty ? widget.pointLabel : null,
      dataKey: _version,
      viewport: widget.viewport,
      zoom: widget.zoom,
      pan: widget.pan,
      doubleTapReset: widget.doubleTapReset,
      complexContent: resolved.any((s) => s.points.length > _complexAfter),
    );
    if (widget.dayButtons.isEmpty) return plot;
    return Column(
      children: [
        Expanded(child: plot),
        SizedBox(height: look.stripGap),
        ValueListenableBuilder<int?>(
          valueListenable: _selection,
          builder: (context, value, _) => ChartKitDayStrip(
            buttons: widget.dayButtons,
            selected:
                value ?? (appearance.holdsSelection ? stops.length - 1 : null),
            onSelect: _select,
            fill: widget.dayFill ?? scheme.surfaceContainerHighest,
            selectedFill: widget.daySelectedFill ?? scheme.surface,
            gap: look.stripGap,
            minHeight: look.stripMinHeight,
            radius: look.stripRadius,
          ),
        ),
      ],
    );
  }
}
