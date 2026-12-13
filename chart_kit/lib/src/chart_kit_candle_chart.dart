import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'chart_kit_axes.dart';
import 'chart_kit_candle_data.dart';
import 'chart_kit_candle_highlight.dart';
import 'chart_kit_candle_painter.dart';
import 'chart_kit_candle_style.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot.dart';
import 'chart_kit_point.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_theme.dart';
import 'chart_kit_tooltip_style.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_touch.dart';

/// Candlesticks: a body from open to close and a wick from low to high at
/// each candle's x. [upColor] draws candles that closed at or above their
/// open, [downColor] the rest; both are the caller's. Candles must be in
/// ascending x. Touch selects the candle nearest in x; the tooltip and the
/// screen reader's words are the caller's, by index into [candles].
///
/// Bounds default to the candles' x range and their lowest low to highest
/// high; the plot is inset by half a body so the first and last are whole.
final class ChartKitCandleChart extends StatefulWidget {
  const ChartKitCandleChart({
    required this.candles,
    required this.upColor,
    required this.downColor,
    this.viewport,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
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
    this.pointLabel,
    this.motion = ChartKitMotion.none,
    super.key,
  });

  final List<ChartKitCandle> candles;

  /// Zoom and pan: the window onto the data, driven from code (a
  /// [ChartKitViewportController]) and by the gestures below, all off by
  /// default. The bounds stay the whole data; see the README's viewport
  /// section for the one-finger rule between selecting and panning.
  final ChartKitViewportController? viewport;
  final ChartKitZoom zoom;
  final bool pan;
  final bool doubleTapReset;
  final Color upColor;
  final Color downColor;
  final double? minX;
  final double? maxX;
  final double? minY;
  final double? maxY;
  final ChartKitAxes axes;

  /// Null reads `ChartKitTheme.candleStyle`, then the defaults.
  final ChartKitCandleStyle? style;
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final ChartKitTooltipStyle tooltipStyle;
  final ValueChanged<int>? onTouch;
  final ValueChanged<ChartKitTouch>? onSelectionChanged;
  final bool hoverSelects;
  final MouseCursor hoverCursor;
  final bool dragSelects;

  /// Holds the selected candle from outside; with one, lifting the finger
  /// does not clear the selection.
  final ChartKitSelectionController? selectionController;

  /// What a screen reader says of candle [index]; null adds no semantics.
  final String Function(int index)? pointLabel;
  final ChartKitMotion motion;

  @override
  State<ChartKitCandleChart> createState() => _ChartKitCandleChartState();
}

final class _ChartKitCandleChartState extends State<ChartKitCandleChart> {
  List<ChartKitCandle>? _of;
  List<ChartKitStop> _stops = const [];
  double _minGap = double.infinity;
  double _lo = 0;
  double _hi = 1;
  double _first = 0;
  double _last = 1;

  /// Stops, the least gap and the value bounds: rebuilt for a new list only.
  void _derive() {
    if (identical(_of, widget.candles)) return;
    _of = widget.candles;
    final drawable = [
      for (final c in widget.candles)
        if (c.isDrawable) c,
    ];
    assert(() {
      for (var i = 1; i < widget.candles.length; i++) {
        if (widget.candles[i].x < widget.candles[i - 1].x) return false;
      }
      return true;
    }(), 'candles must be in ascending x');
    _stops = [
      for (final c in widget.candles)
        ChartKitStop(c.x, [
          if (c.isDrawable) ...[
            ChartKitMark(ChartKitPoint(c.x, c.top)),
            ChartKitMark(ChartKitPoint(c.x, c.bottom)),
          ],
        ]),
    ];
    _minGap = double.infinity;
    for (var i = 1; i < drawable.length; i++) {
      final gap = drawable[i].x - drawable[i - 1].x;
      if (gap > 0) _minGap = math.min(_minGap, gap);
    }
    _first = drawable.isEmpty ? 0 : drawable.first.x;
    _last = drawable.isEmpty ? 1 : drawable.last.x;
    _lo = drawable.isEmpty ? 0 : drawable.map((c) => c.bottom).reduce(math.min);
    _hi = drawable.isEmpty ? 1 : drawable.map((c) => c.top).reduce(math.max);
  }

  @override
  Widget build(BuildContext context) {
    _derive();
    final candles = widget.candles;
    final style =
        widget.style ??
        ChartKitTheme.of(context).candleStyle ??
        const ChartKitCandleStyle();
    final scheme = Theme.of(context).colorScheme;
    return ChartKitPlot(
      minX: widget.minX ?? _first,
      maxX: widget.maxX ?? _last,
      minY: widget.minY ?? _lo,
      maxY: widget.maxY ?? _hi,
      axes: widget.axes,
      inset: style.bodyWidth / 2,
      stops: _stops,
      motion: widget.motion,
      dataKey: Object.hashAll(candles),
      complexContent: candles.length > 500,
      tooltipBuilder: widget.tooltipBuilder,
      tooltipStyle: widget.tooltipStyle,
      onTouch: widget.onTouch,
      // Claims touches (and horizontal drags) only for someone who listens.
      interactive:
          _stops.isNotEmpty &&
          (widget.onTouch != null ||
              widget.onSelectionChanged != null ||
              widget.tooltipBuilder != null ||
              widget.selectionController != null),
      onSelectionChanged: widget.onSelectionChanged,
      hoverSelects: widget.hoverSelects,
      hoverCursor: widget.hoverCursor,
      dragSelects: widget.dragSelects,
      selection: widget.selectionController,
      pointLabel: widget.pointLabel,
      viewport: widget.viewport,
      zoom: widget.zoom,
      pan: widget.pan,
      doubleTapReset: widget.doubleTapReset,
      contentPainter: (layout) => ChartKitCandlePainter(
        candles: candles,
        layout: layout,
        style: style,
        upColor: widget.upColor,
        downColor: widget.downColor,
        minGap: _minGap,
      ),
      selectionOverlay: (context, layout, index) => IgnorePointer(
        child: CustomPaint(
          painter: ChartKitCandleHighlightPainter(
            layout: layout,
            x: candles[index].x,
            width:
                ChartKitCandlePainter.bodyWidthOf(layout, style, _minGap) +
                style.highlightPad * 2,
            color: scheme.onSurfaceVariant.withValues(
              alpha: style.highlightAlpha,
            ),
          ),
        ),
      ),
    );
  }
}
