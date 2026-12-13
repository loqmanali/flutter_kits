import 'package:flutter/widgets.dart';

import 'chart_kit_fade_in.dart';
import 'chart_kit_look.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_selection_painter.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_tooltip_layer.dart';
import 'chart_kit_tooltip_style.dart';

/// What the selected stop shows: the marker, the chart's overlay and the
/// tooltip. Rebuilds with [selection] and nothing else does.
final class ChartKitSelectionLayer extends StatelessWidget {
  const ChartKitSelectionLayer({
    required this.selection,
    required this.holds,
    required this.layout,
    required this.stops,
    required this.look,
    required this.motion,
    required this.direction,
    required this.showMarker,
    required this.showsTooltip,
    required this.markerColor,
    required this.surface,
    required this.cursorColor,
    required this.dark,
    required this.tooltipStyle,
    required this.tooltipMargin,
    required this.excludeTooltipSemantics,
    this.tooltipBuilder,
    this.selectionOverlay,
    super.key,
  });

  final ValueNotifier<int?> selection;

  /// A look that holds its selection reads null as the last stop.
  final bool holds;
  final ChartKitPlotLayout layout;
  final List<ChartKitStop> stops;
  final ChartKitLook look;
  final ChartKitMotion motion;
  final TextDirection direction;
  final bool showMarker;
  final bool showsTooltip;
  final Color markerColor;
  final Color surface;
  final Color cursorColor;
  final bool dark;
  final ChartKitTooltipStyle tooltipStyle;
  final double tooltipMargin;
  final bool excludeTooltipSemantics;
  final Widget Function(BuildContext context, int index)? tooltipBuilder;
  final Widget Function(
    BuildContext context,
    ChartKitPlotLayout layout,
    int index,
  )?
  selectionOverlay;

  int? _effective(int? value) {
    if (stops.isEmpty) return null;
    if (value != null) return value >= 0 && value < stops.length ? value : null;
    return holds ? stops.length - 1 : null;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int?>(
    valueListenable: selection,
    builder: (context, value, _) {
      final index = _effective(value);
      if (index == null) return const SizedBox.shrink();
      final stop = stops[index];
      // A stop panned out of a zoomed window shows no marker or tooltip.
      if (!layout.showsX(stop.x)) return const SizedBox.shrink();
      return Stack(
        fit: StackFit.expand,
        children: [
          if (showMarker)
            ChartKitFadeIn(
              key: ValueKey('marker.$index'),
              motion: motion,
              duration: motion.quick,
              builder: (context, t) => IgnorePointer(
                child: CustomPaint(
                  painter: ChartKitSelectionPainter(
                    layout: layout,
                    stop: stop,
                    look: look,
                    fallbackColor: markerColor,
                    surface: surface,
                    cursorColor: cursorColor,
                    dark: dark,
                    progress: t,
                  ),
                ),
              ),
            ),
          if (selectionOverlay != null)
            selectionOverlay!(context, layout, index),
          if (tooltipBuilder != null && showsTooltip)
            ExcludeSemantics(
              excluding: excludeTooltipSemantics,
              child: ChartKitTooltipLayer(
                layout: layout,
                stop: stop,
                index: index,
                look: look,
                style: tooltipStyle,
                margin: tooltipMargin,
                motion: motion,
                direction: direction,
                builder: tooltipBuilder!,
                showsMarker: showMarker,
              ),
            ),
        ],
      );
    },
  );
}
