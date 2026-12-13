import 'package:flutter/widgets.dart';

import 'chart_kit_fade_in.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_scatter_model.dart';
import 'chart_kit_scatter_selection_painter.dart';
import 'chart_kit_scatter_style.dart';
import 'chart_kit_tooltip.dart';
import 'chart_kit_tooltip_layout.dart';
import 'chart_kit_tooltip_style.dart';

/// What the selected point shows: its ring and halo, and the caller's
/// tooltip placed clear of the mark. Rebuilds with [selection] only.
final class ChartKitScatterSelectionLayer extends StatelessWidget {
  const ChartKitScatterSelectionLayer({
    required this.selection,
    required this.model,
    required this.layout,
    required this.style,
    required this.surface,
    required this.motion,
    required this.direction,
    required this.tooltipStyle,
    required this.tooltipMargin,
    required this.excludeTooltipSemantics,
    this.tooltipBuilder,
    super.key,
  });

  final ValueNotifier<int?> selection;
  final ChartKitScatterModel model;
  final ChartKitPlotLayout layout;
  final ChartKitScatterStyle style;
  final Color surface;
  final ChartKitMotion motion;
  final TextDirection direction;
  final ChartKitTooltipStyle tooltipStyle;
  final double tooltipMargin;
  final bool excludeTooltipSemantics;
  final Widget Function(BuildContext context, int index)? tooltipBuilder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int?>(
    valueListenable: selection,
    builder: (context, value, _) {
      if (value == null || value < 0 || value >= model.length) {
        return const SizedBox.shrink();
      }
      if (!model.xs[value].isFinite || !model.ys[value].isFinite) {
        return const SizedBox.shrink();
      }
      final at = Offset(
        layout.xOf(model.xs[value]),
        layout.yOf(model.ys[value]),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          ChartKitFadeIn(
            key: ValueKey('scatter.marker.$value'),
            motion: motion,
            duration: motion.quick,
            builder: (context, t) => IgnorePointer(
              child: CustomPaint(
                painter: ChartKitScatterSelectionPainter(
                  model: model,
                  layout: layout,
                  index: value,
                  style: style,
                  surface: surface,
                  progress: t,
                ),
              ),
            ),
          ),
          if (tooltipBuilder != null)
            ExcludeSemantics(
              excluding: excludeTooltipSemantics,
              child: IgnorePointer(
                child: ChartKitFadeIn(
                  key: ValueKey('scatter.tooltip.$value'),
                  motion: motion,
                  duration: motion.quick,
                  builder: (context, t) => Opacity(
                    opacity: t,
                    child: CustomSingleChildLayout(
                      delegate: ChartKitTooltipLayout(
                        anchor: at,
                        margin: tooltipMargin,
                        marks: [at],
                        markRadius: ChartKitScatterSelectionPainter.reachOf(
                          style,
                          model.radii[value],
                        ),
                      ),
                      child: Directionality(
                        textDirection: direction,
                        child: ChartKitTooltip(
                          style: tooltipStyle,
                          child: tooltipBuilder!(context, value),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
