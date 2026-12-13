import 'package:material_ui/material_ui.dart';

import 'chart_kit_axes.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot.dart';
import 'chart_kit_scatter_model.dart';
import 'chart_kit_scatter_painter.dart';
import 'chart_kit_scatter_selection_layer.dart';
import 'chart_kit_scatter_semantics.dart';
import 'chart_kit_scatter_series.dart';
import 'chart_kit_scatter_style.dart';
import 'chart_kit_theme.dart';
import 'chart_kit_tooltip_style.dart';
import 'chart_kit_touch.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';

/// A scatter or bubble chart: points anywhere in the plane (x in any order),
/// each series with its own colour, radius and shape, a bubble's radius from
/// its value. Touch selects the nearest point in both axes within
/// [ChartKitScatterStyle.hitRadius]. Every selection, label and tooltip
/// speaks a flat index: the points of the first series in order, then the
/// second's, and so on.
///
/// Axes, grid and annotations are [ChartKitPlot]'s. Bounds default to the
/// data's, and the plot is inset by the largest radius so no mark is cut.
final class ChartKitScatterChart extends StatefulWidget {
  const ChartKitScatterChart({
    required this.series,
    this.minX,
    this.maxX,
    this.minY,
    this.maxY,
    this.axes = const ChartKitAxes(),
    this.style,
    this.tooltipBuilder,
    this.tooltipStyle = const ChartKitTooltipStyle(),
    this.onTouch,
    this.onSelectionChanged,
    this.hoverSelects = true,
    this.hoverCursor = MouseCursor.defer,
    this.dragSelects = true,
    this.selectionController,
    this.surfaceColor,
    this.pointLabel,
    this.motion = ChartKitMotion.none,
    this.viewport,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
    super.key,
  });

  final List<ChartKitScatterSeries> series;
  final double? minX;
  final double? maxX;
  final double? minY;
  final double? maxY;
  final ChartKitAxes axes;

  /// Null reads `ChartKitTheme.scatterStyle`, then the defaults.
  final ChartKitScatterStyle? style;

  /// Content of the tooltip for the selected flat index.
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final ChartKitTooltipStyle tooltipStyle;

  /// Called with the flat index when the touch lands on another point.
  final ValueChanged<int>? onTouch;

  /// Every selection event with its cause (see [ChartKitTouch]).
  final ValueChanged<ChartKitTouch>? onSelectionChanged;
  final bool hoverSelects;
  final MouseCursor hoverCursor;

  /// Horizontal drags select; off leaves them to a scrolling parent.
  final bool dragSelects;

  /// Holds the selected flat index from outside; with one, lifting the finger
  /// does not clear the selection.
  final ChartKitSelectionController? selectionController;

  /// Ring colour round the selected mark; null is `ColorScheme.surface`.
  final Color? surfaceColor;

  /// What a screen reader says of flat index [index] (the caller's words);
  /// null adds no semantics, else one node per point, ordered by x then y.
  final String Function(int index)? pointLabel;
  final ChartKitMotion motion;

  /// Zoom and pan, off by default (see [ChartKitLineChart.viewport]).
  final ChartKitViewportController? viewport;
  final ChartKitZoom zoom;
  final bool pan;
  final bool doubleTapReset;

  @override
  State<ChartKitScatterChart> createState() => _ChartKitScatterChartState();
}

final class _ChartKitScatterChartState extends State<ChartKitScatterChart> {
  late ChartKitScatterModel _model;

  @override
  void initState() {
    super.initState();
    _model = ChartKitScatterModel(widget.series);
  }

  @override
  void didUpdateWidget(ChartKitScatterChart old) {
    super.didUpdateWidget(old);
    if (!identical(old.series, widget.series)) {
      final next = ChartKitScatterModel(widget.series);
      if (next.signature != _model.signature || next.length != _model.length) {
        _model = next;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    final theme = Theme.of(context);
    final geometry = ChartKitTheme.of(context);
    final model = _model;
    final style =
        widget.style ?? geometry.scatterStyle ?? const ChartKitScatterStyle();
    return ChartKitPlot(
      minX: widget.minX ?? model.minX,
      maxX: widget.maxX ?? model.maxX,
      minY: widget.minY ?? model.minY,
      maxY: widget.maxY ?? model.maxY,
      axes: widget.axes,
      inset: model.maxRadius,
      motion: widget.motion,
      dataKey: model.signature,
      complexContent: model.length > 1000,
      contentPainter: (l) => ChartKitScatterPainter(model: model, layout: l),
      // The nearest point in both axes, from the model's grid index.
      hitTest: (layout, at) =>
          model.indexFor(layout, style.hitRadius).nearest(at.dx, at.dy),
      interactive:
          model.finite.isNotEmpty &&
          (widget.onTouch != null ||
              widget.onSelectionChanged != null ||
              widget.tooltipBuilder != null ||
              widget.selectionController != null),
      onTouch: widget.onTouch,
      onSelectionChanged: widget.onSelectionChanged,
      hoverSelects: widget.hoverSelects,
      hoverCursor: widget.hoverCursor,
      dragSelects: widget.dragSelects,
      selection: widget.selectionController,
      semanticsBuilder: widget.pointLabel == null || model.order.isEmpty
          ? null
          : (context, layout, select) => ChartKitScatterSemantics(
              model: model,
              layout: layout,
              reach: style.semanticsReach,
              labelOf: widget.pointLabel!,
              onSelect: select,
            ),
      selectionBuilder: (context, layout, selection) =>
          ChartKitScatterSelectionLayer(
            selection: selection,
            model: model,
            layout: layout,
            style: style,
            surface: widget.surfaceColor ?? theme.colorScheme.surface,
            motion: widget.motion.of(context),
            direction: ambient,
            tooltipStyle: widget.tooltipStyle,
            tooltipMargin: widget.tooltipStyle.margin ?? geometry.tooltipMargin,
            excludeTooltipSemantics: widget.pointLabel != null,
            tooltipBuilder: widget.tooltipBuilder,
          ),
      viewport: widget.viewport,
      zoom: widget.zoom,
      pan: widget.pan,
      doubleTapReset: widget.doubleTapReset,
    );
  }
}
