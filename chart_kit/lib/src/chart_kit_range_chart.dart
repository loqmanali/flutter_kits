import 'package:material_ui/material_ui.dart';

import 'chart_kit_appearance.dart';
import 'chart_kit_axes.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot.dart';
import 'chart_kit_point.dart';
import 'chart_kit_range_label.dart';
import 'chart_kit_range_painter.dart';
import 'chart_kit_range_series.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_theme.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_touch.dart';

/// Range bars: one rounded capsule per interval, its top end the upper value
/// and its bottom end the lower. Any low/high pair. The latest interval
/// starts selected (full colour, its two ends labelled by [valueLabel]);
/// touching selects another. There is no tooltip: the caller shows the
/// selected reading itself, told by [onTouch].
final class ChartKitRangeChart extends StatefulWidget {
  const ChartKitRangeChart({
    required this.series,
    required this.minY,
    required this.maxY,
    this.minX,
    this.maxX,
    this.axes = const ChartKitAxes(),
    this.valueLabel,
    this.labelFill,
    this.onTouch,
    this.motion = ChartKitMotion.none,
    this.slot = 1,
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

  final ChartKitRangeSeries series;

  /// Zoom and pan: the window onto the data, driven from code (a
  /// [ChartKitViewportController]) and by the gestures below, all off by
  /// default. The bounds stay the whole data; see the README's viewport
  /// section for the one-finger rule between selecting and panning.
  final ChartKitViewportController? viewport;
  final ChartKitZoom zoom;
  final bool pan;
  final bool doubleTapReset;

  /// Bounds; a null x bound fits the points with half a capsule of room.
  final double? minX;
  final double? maxX;
  final double minY;
  final double maxY;
  final ChartKitAxes axes;

  /// The figure written at an end of the selected capsule; null writes none.
  final Widget Function(BuildContext context, double value)? valueLabel;

  /// The chip behind a label; null is `ColorScheme.surface`.
  final Color? labelFill;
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
  final ChartKitMotion motion;

  /// The x span of one day slot, centred on its multiples: readings whose x
  /// round to the same slot share it, and a slot holding
  /// `ChartKitLook.capsuleCrowdedFrom` or more narrows every capsule to
  /// `capsuleCrowdedWidth`. Placement stays the caller's x.
  final double slot;

  /// What a screen reader says of reading [index] (see [ChartKitPlot.pointLabel]).
  final String Function(int index)? pointLabel;

  @override
  State<ChartKitRangeChart> createState() => _ChartKitRangeChartState();
}

final class _ChartKitRangeChartState extends State<ChartKitRangeChart> {
  final _own = ValueNotifier<int?>(null);

  ValueNotifier<int?> get _selection => widget.selectionController ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = ChartKitTheme.of(context).look(ChartKitAppearance.capsule);
    final points = widget.series.points;
    final xs = [for (final p in points) p.x];
    final perSlot = <int, int>{};
    for (final x in xs) {
      perSlot.update(
        (x / widget.slot).round(),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    final crowded = perSlot.values.any((n) => n >= look.capsuleCrowdedFrom);
    final capsule = crowded ? look.capsuleCrowdedWidth : look.capsuleWidth;
    final lo = xs.isEmpty ? 0.0 : xs.reduce((a, b) => a < b ? a : b);
    final hi = xs.isEmpty ? 1.0 : xs.reduce((a, b) => a > b ? a : b);
    return ChartKitPlot(
      minX: widget.minX ?? lo,
      maxX: widget.maxX ?? hi,
      minY: widget.minY,
      maxY: widget.maxY,
      axes: widget.axes,
      inset: capsule / 2,
      appearance: ChartKitAppearance.capsule,
      contentPainter: (layout) => ChartKitRangePainter(
        series: widget.series,
        layout: layout,
        width: capsule,
        selection: _selection,
      ),
      stops: [
        for (final p in points)
          ChartKitStop(p.x, [
            ChartKitMark(ChartKitPoint(p.x, p.high)),
            ChartKitMark(ChartKitPoint(p.x, p.low)),
          ]),
      ],
      onTouch: widget.onTouch,
      onSelectionChanged: widget.onSelectionChanged,
      hoverSelects: widget.hoverSelects,
      hoverCursor: widget.hoverCursor,
      dragSelects: widget.dragSelects,
      selection: _selection,
      motion: widget.motion,
      pointLabel: widget.pointLabel,
      viewport: widget.viewport,
      zoom: widget.zoom,
      pan: widget.pan,
      doubleTapReset: widget.doubleTapReset,
      dataKey: Object.hashAll(points),
      selectionOverlay: widget.valueLabel == null
          ? null
          : (context, layout, index) {
              final p = points[index];
              final fill =
                  widget.labelFill ?? Theme.of(context).colorScheme.surface;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ChartKitRangeLabel(
                    layout: layout,
                    x: p.x,
                    y: p.high,
                    above: true,
                    look: look,
                    fill: fill,
                    child: widget.valueLabel!(context, p.high),
                  ),
                  ChartKitRangeLabel(
                    layout: layout,
                    x: p.x,
                    y: p.low,
                    above: false,
                    look: look,
                    fill: fill,
                    child: widget.valueLabel!(context, p.low),
                  ),
                ],
              );
            },
    );
  }
}
