import 'package:material_ui/material_ui.dart';

import 'chart_kit_appearance.dart';
import 'chart_kit_axes.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot_frame.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_plot_memo.dart';
import 'chart_kit_plot_listen.dart';
import 'chart_kit_point_semantics.dart';
import 'chart_kit_selection_layer.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_theme.dart';
import 'chart_kit_tooltip_style.dart';
import 'chart_kit_touch.dart';
import 'chart_kit_touch_layer.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_viewport_gestures.dart';

/// What every chart shares: the grid, the axis labels, the selection, the
/// touch and the tooltip, around the chart's own painter. Fills the space it
/// is given (which must be bounded). Always left to right: x is time.
///
/// Stateful only to own the selected index in a [ValueNotifier] (or use the
/// [selection] a chart shares), so a touch rebuilds the selection and tooltip
/// layers and nothing else; there is no `setState`.
final class ChartKitPlot extends StatefulWidget {
  const ChartKitPlot({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.contentPainter,
    this.axes = const ChartKitAxes(),
    this.inset = 0,
    this.stops = const [],
    this.appearance = ChartKitAppearance.classic,
    this.showMarker = false,
    this.tooltipBuilder,
    this.tooltipStyle = const ChartKitTooltipStyle(),
    this.onTouch,
    this.onSelectionChanged,
    this.hoverSelects = true,
    this.hoverCursor = MouseCursor.defer,
    this.dragSelects = true,
    this.selection,
    this.surfaceColor,
    this.cursorColor,
    this.motion = ChartKitMotion.none,
    this.dataKey,
    this.complexContent = false,
    this.selectionOverlay,
    this.pointLabel,
    this.itemAt,
    this.hitTest,
    this.interactive,
    this.selectionBuilder,
    this.semanticsBuilder,
    this.viewport,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
    super.key,
  });

  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final ChartKitAxes axes;
  final double inset;

  /// The chart's own painter, given the layout it must draw into.
  final CustomPainter Function(ChartKitPlotLayout layout) contentPainter;

  /// Everything a finger can select, in x order.
  final List<ChartKitStop> stops;
  final ChartKitAppearance appearance;

  /// Draws the selected stop's rule and enlarged marks.
  final bool showMarker;

  /// Content of the tooltip for stop [index]; drawn only by looks that show a
  /// tooltip card ([ChartKitAppearance.showsTooltip]).
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final ChartKitTooltipStyle tooltipStyle;

  /// Called when the finger lands on, or moves to, another stop.
  final ValueChanged<int>? onTouch;

  /// Every selection event, with what caused it (see [ChartKitTouch]).
  final ValueChanged<ChartKitTouch>? onSelectionChanged;

  /// A hovering mouse selects the stop under it; false leaves it to click.
  final bool hoverSelects;
  final MouseCursor hoverCursor;

  /// Dragging horizontally selects. Off, the plot claims no drag (a
  /// `PageView` wins it) and a tap still selects.
  final bool dragSelects;

  /// Shared selection; null keeps the plot's own. A
  /// [ChartKitSelectionController] also owns persistence: lifting the
  /// finger or the mouse leaving does not clear it. A look that holds its
  /// selection ([ChartKitAppearance.holdsSelection]) reads null as the last
  /// stop.
  final ValueNotifier<int?>? selection;

  /// Ring and hollow-dot colour; null is `ColorScheme.surface`.
  final Color? surfaceColor;

  /// The selection rule; null is `ColorScheme.onSurfaceVariant`.
  final Color? cursorColor;
  final ChartKitMotion motion;

  /// Changes when the data does, so the drawing fades in again.
  final Object? dataKey;

  /// Hints that the content is costly to draw, so the raster may be cached.
  final bool complexContent;

  /// Extra content for the selected stop (the capsule's end values), laid
  /// over the plot in the same coordinates.
  final Widget Function(
    BuildContext context,
    ChartKitPlotLayout layout,
    int index,
  )?
  selectionOverlay;

  /// What a screen reader says of stop [index]: the caller's own words (the
  /// kit holds none). Null adds no semantics; otherwise one node per stop,
  /// in time order, whose tap selects the stop.
  final String Function(int index)? pointLabel;

  /// Which item of `stop` (a bar rod or stack segment) the plot position `at`
  /// is over, as `ChartKitTouch.itemIndex`; moving to another item of the
  /// same stop is a `move` event. Null reports none.
  final int? Function(ChartKitPlotLayout layout, int stop, Offset at)? itemAt;

  /// The stop (or point) under a pointer, in [layout]; replaces nearest-in-x
  /// for a chart whose points are not in x order (a scatter). Null: none.
  final int? Function(ChartKitPlotLayout layout, Offset position)? hitTest;

  /// Whether touching selects; null derives it from listeners, stops, look.
  final bool? interactive;

  /// Draws the selection in place of the stops' marker, overlay and tooltip
  /// (a scatter point is not a stop).
  final Widget Function(
    BuildContext context,
    ChartKitPlotLayout layout,
    ValueNotifier<int?> selection,
  )?
  selectionBuilder;

  /// Semantics nodes in place of [pointLabel]'s per-stop ones, with a
  /// callback that selects a target; the axis figures then stay out of
  /// semantics, as with [pointLabel].
  final Widget Function(
    BuildContext context,
    ChartKitPlotLayout layout,
    ValueChanged<int> select,
  )?
  semanticsBuilder;

  /// The window onto the data: the `min`/`max` bounds are the whole data,
  /// the layout maps the window. See [ChartKitViewportController].
  final ChartKitViewportController? viewport;

  /// Pinch, wheel and trackpad zoom of these axes; off by default.
  final ChartKitZoom zoom;

  /// A drag slides the window (see [ChartKitViewportGestures.pan]).
  final bool pan;

  /// A double tap resets the window to the controller's `initial`.
  final bool doubleTapReset;

  @override
  State<ChartKitPlot> createState() => _ChartKitPlotState();
}

final class _ChartKitPlotState extends State<ChartKitPlot> {
  final _own = ValueNotifier<int?>(null);
  ChartKitViewportController? _ownView; // made only if a gesture asks
  late ValueNotifier<int?> _listened;
  bool _writing = false;
  ChartKitPlotLayout? _layout;

  ValueNotifier<int?> get _selection => widget.selection ?? _own;

  final _memo = ChartKitPlotMemo();
  List<double> get _stopXs => _memo.xsOf(widget.stops);

  bool get _holds => widget.appearance.holdsSelection;

  @override
  void initState() {
    super.initState();
    _listened = _selection..addListener(_onValue);
  }

  @override
  void didUpdateWidget(ChartKitPlot old) {
    super.didUpdateWidget(old);
    if (!identical(_listened, _selection)) {
      _listened.removeListener(_onValue);
      _listened = _selection..addListener(_onValue);
    }
  }

  @override
  void dispose() {
    _listened.removeListener(_onValue);
    _own.dispose();
    _ownView?.dispose();
    super.dispose();
  }

  /// A value the plot did not write itself came from code.
  void _onValue() => _writing
      ? null
      : widget.onSelectionChanged?.call(
          ChartKitTouch(
            index: _selection.value,
            kind: ChartKitTouchKind.programmatic,
          ),
        );

  void _write(int? index) {
    _writing = true;
    _selection.value = index;
    _writing = false;
  }

  void _touch(int? index, ChartKitTouchKind kind, [Offset? position]) {
    final report = widget.onSelectionChanged;
    final event = ChartKitTouch(
      index: index,
      kind: kind,
      localPosition: position,
      itemIndex: index == null || position == null
          ? null
          : widget.itemAt?.call(_layout!, index, position),
    );
    if (index == null) {
      _memo.item = null;
      report?.call(event);
      // A held look or a controller keeps what is selected.
      if (_holds || widget.selection is ChartKitSelectionController) return;
      if (_selection.value != null) _write(null);
      return;
    }
    final changed = index != _selection.value;
    if (changed) _write(index);
    final itemChanged = !changed && event.itemIndex != _memo.item;
    _memo.item = event.itemIndex;
    if (changed ||
        itemChanged ||
        (kind != ChartKitTouchKind.move && kind != ChartKitTouchKind.hover)) {
      report?.call(event);
    }
    if (changed) widget.onTouch?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final geometry = ChartKitTheme.of(context);
    final look = geometry.look(widget.appearance);
    final motion = widget.motion.of(context);
    final axes = widget.axes;
    final gestures = ChartKitViewportGestures.of(
      given: widget.viewport,
      fallback: () => _ownView ??= ChartKitViewportController(),
      zoom: widget.zoom,
      pan: widget.pan,
      doubleTapReset: widget.doubleTapReset,
    );
    final bounds = ChartKitViewport(
      minX: widget.minX,
      maxX: widget.maxX,
      minY: widget.minY,
      maxY: widget.maxY,
    );
    final selects =
        widget.interactive ??
        (widget.stops.isNotEmpty &&
            (widget.onTouch != null ||
                widget.onSelectionChanged != null ||
                widget.tooltipBuilder != null ||
                widget.showMarker ||
                _holds));
    final named = widget.pointLabel != null || widget.semanticsBuilder != null;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ChartKitPlotListen(
        listenable: gestures?.controller,
        builder: (context, box) {
          gestures?.controller.attach(bounds);
          final win = gestures?.controller.window ?? bounds;
          final layout = ChartKitPlotLayout(
            size: box.biggest,
            axes: axes,
            minX: win.minX,
            maxX: win.maxX,
            minY: win.minY ?? widget.minY,
            maxY: win.maxY ?? widget.maxY,
            inset: widget.inset,
            direction: ambient,
            windowed: gestures != null && win != bounds,
            titleInsets:
                axes.titles?.insets(
                  context,
                  box.biggest,
                  ambient,
                  axes.xLabelHeight,
                ) ??
                EdgeInsets.zero,
          );
          _layout = layout;
          return Stack(
            fit: StackFit.expand,
            children: [
              ChartKitPlotFrame(
                layout: layout,
                appearance: widget.appearance,
                motion: motion,
                direction: ambient,
                excludeFigures: named,
                dataKey: widget.dataKey,
                content: CustomPaint(
                  painter: widget.contentPainter(layout),
                  size: Size.infinite,
                  isComplex: widget.complexContent,
                ),
              ),
              if (selects || (gestures?.enabled ?? false))
                ChartKitTouchLayer(
                  layout: layout,
                  xs: _stopXs,
                  onTouched: _touch,
                  dragSelects: widget.dragSelects,
                  hoverSelects: widget.hoverSelects,
                  cursor: widget.hoverCursor,
                  longPress: widget.onSelectionChanged != null,
                  hitTest: widget.hitTest,
                  selects: selects,
                  gestures: gestures,
                ),
              if (widget.semanticsBuilder != null)
                widget.semanticsBuilder!(
                  context,
                  layout,
                  (i) => _touch(i, ChartKitTouchKind.semantics),
                )
              else if (widget.pointLabel != null && widget.stops.isNotEmpty)
                ChartKitPointSemantics(
                  layout: layout,
                  stops: widget.stops,
                  labelOf: widget.pointLabel!,
                  onSelect: (i) => _touch(i, ChartKitTouchKind.semantics),
                ),
              if (widget.selectionBuilder != null)
                widget.selectionBuilder!(context, layout, _selection)
              else
                ChartKitSelectionLayer(
                  selection: _selection,
                  holds: _holds,
                  layout: layout,
                  stops: widget.stops,
                  look: look,
                  motion: motion,
                  direction: ambient,
                  showMarker: widget.showMarker,
                  showsTooltip: widget.appearance.showsTooltip,
                  markerColor: scheme.primary,
                  surface: widget.surfaceColor ?? scheme.surface,
                  cursorColor: widget.cursorColor ?? scheme.onSurfaceVariant,
                  dark: theme.brightness == Brightness.dark,
                  tooltipStyle: widget.tooltipStyle,
                  tooltipMargin:
                      widget.tooltipStyle.margin ?? geometry.tooltipMargin,
                  excludeTooltipSemantics: named,
                  tooltipBuilder: widget.tooltipBuilder,
                  selectionOverlay: widget.selectionOverlay,
                ),
            ],
          );
        },
      ),
    );
  }
}
