import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'chart_kit_fade_in.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_radar_data_set.dart';
import 'chart_kit_radar_geometry.dart';
import 'chart_kit_radar_painter.dart';
import 'chart_kit_radar_semantics.dart';
import 'chart_kit_radar_style.dart';
import 'chart_kit_theme.dart';

/// A radar (spider) chart: one axis per [titles] entry, one polygon per data
/// set. Axes run from [startAngle] in the caller's order; [clockwise] is the
/// caller's choice and is **not** mirrored by the ambient text direction.
///
/// Fills the space it is given (bounded; an unbounded axis falls back to 300
/// wide, square). Titles wrap at a share of the width and are never cut; the
/// ring is sized (and the titles' wrap narrowed or widened) so every title
/// stays inside the box and clear of the others. The grid
/// and data sets are one layer, rebuilt only when the data, size or style
/// change; the selection is a second layer repainted by [selection] alone, so
/// a touch rebuilds nothing. Values are never animated: [motion] only fades
/// the chart in, and reduced motion shows it at once.
///
/// A touch within the style's hit radius of a corner selects that corner
/// (and its data set); inside a polygon it selects the data set; elsewhere it
/// clears. Titles are text; the kit does not lay out widgets as titles.
final class ChartKitRadarChart extends StatefulWidget {
  const ChartKitRadarChart({
    required this.titles,
    required this.dataSets,
    this.min = 0,
    this.max,
    this.ticks = 4,
    this.gridShape = ChartKitRadarGridShape.polygon,
    this.startAngle = -math.pi / 2,
    this.clockwise = true,
    this.style,
    this.titleStyle,
    this.titleColor,
    this.gridColor,
    this.ringColor,
    this.selection,
    this.onSelect,
    this.semanticsLabelOf,
    this.vertexLabelOf,
    this.motion = ChartKitMotion.none,
    super.key,
  }) : assert(ticks >= 1);

  /// One per axis; at least three, or nothing is drawn.
  final List<String> titles;
  final List<ChartKitRadarDataSet> dataSets;

  /// The value at the centre.
  final double min;

  /// The value at the outer ring; null is the largest value of any data set
  /// (1 when none exceeds [min]).
  final double? max;

  /// Rings between the centre and the outer one, outer included.
  final int ticks;
  final ChartKitRadarGridShape gridShape;

  /// Screen angle of the first axis, radians; the default is 12 o'clock.
  final double startAngle;
  final bool clockwise;

  /// Null reads `ChartKitTheme.radarStyle`, then the defaults.
  final ChartKitRadarStyle? style;

  /// Null is `textTheme.labelMedium`.
  final TextStyle? titleStyle;

  /// Null is `ColorScheme.onSurface`.
  final Color? titleColor;

  /// Rings and axes; null is `ColorScheme.outlineVariant`.
  final Color? gridColor;

  /// The ring round a marked corner; null is `ColorScheme.surface`.
  final Color? ringColor;

  /// What is selected; null keeps the chart's own.
  final ValueNotifier<ChartKitRadarSelection?>? selection;
  final ValueChanged<ChartKitRadarSelection?>? onSelect;

  /// What a screen reader says of data set [index]; null falls back to the
  /// data set's `semanticsLabel`, then its `label`.
  final String? Function(int index)? semanticsLabelOf;

  /// What a screen reader says of one vertex (data set, axis). When given the
  /// chart exposes one node per vertex, data set by data set and axis by axis,
  /// instead of one per data set; a null or empty label leaves that vertex
  /// without a node. Activating a node selects that vertex.
  final String? Function(int dataSet, int axis)? vertexLabelOf;
  final ChartKitMotion motion;

  /// The outer ring's value for [dataSets] when [max] is null.
  static double maxOf(List<ChartKitRadarDataSet> dataSets, double min) {
    var top = min;
    for (final d in dataSets) {
      for (final v in d.values) {
        if (v.isFinite && v > top) top = v;
      }
    }
    return top > min ? top : min + 1;
  }

  @override
  State<ChartKitRadarChart> createState() => _ChartKitRadarChartState();
}

final class _ChartKitRadarChartState extends State<ChartKitRadarChart> {
  final _own = ValueNotifier<ChartKitRadarSelection?>(null);
  ChartKitRadarGeometry? _geometry;

  ValueNotifier<ChartKitRadarSelection?> get _selection =>
      widget.selection ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _select(ChartKitRadarSelection? value) {
    if (_selection.value == value) return;
    _selection.value = value;
    widget.onSelect?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final titleStyle =
        widget.titleStyle ?? theme.textTheme.labelMedium ?? const TextStyle();
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final motion = widget.motion.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
        final h = c.maxHeight.isFinite ? c.maxHeight : w;
        final next = ChartKitRadarGeometry(
          size: Size(w, h),
          titles: widget.titles,
          dataSets: widget.dataSets,
          min: widget.min,
          max:
              widget.max ??
              ChartKitRadarChart.maxOf(widget.dataSets, widget.min),
          ticks: widget.ticks,
          gridShape: widget.gridShape,
          startAngle: widget.startAngle,
          clockwise: widget.clockwise,
          style:
              widget.style ??
              ChartKitTheme.of(context).radarStyle ??
              const ChartKitRadarStyle(),
          titleStyle: titleStyle,
          textDirection: direction,
          textScaler: scaler,
        );
        // Equal inputs keep the old instance, so its paths are reused and
        // the painters see no change.
        final g = _geometry = _geometry == next ? _geometry! : next;
        final child = SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _select(g.hitTest(d.localPosition)),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: ChartKitRadarPainter(
                              geometry: g,
                              gridColor:
                                  widget.gridColor ?? scheme.outlineVariant,
                              titleColor: widget.titleColor ?? scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: ChartKitRadarSelectionPainter(
                              geometry: g,
                              selection: _selection,
                              ringColor: widget.ringColor ?? scheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: ChartKitRadarSemantics(
                  geometry: g,
                  labelOf: (i) =>
                      widget.semanticsLabelOf?.call(i) ??
                      widget.dataSets[i].semanticsLabel ??
                      widget.dataSets[i].label,
                  onSelect: (i) => _select(ChartKitRadarSelection(i)),
                  vertexLabelOf: widget.vertexLabelOf,
                  onSelectVertex: (d, a) =>
                      _select(ChartKitRadarSelection(d, a)),
                ),
              ),
            ],
          ),
        );
        return ChartKitFadeIn(
          motion: motion,
          duration: motion.arrive,
          builder: (context, t) =>
              t >= 1 ? child : Opacity(opacity: t, child: child),
        );
      },
    );
  }
}
