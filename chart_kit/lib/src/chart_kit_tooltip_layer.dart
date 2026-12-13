import 'package:flutter/widgets.dart';

import 'chart_kit_fade_in.dart';
import 'chart_kit_look.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_selection_painter.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_tooltip.dart';
import 'chart_kit_tooltip_layout.dart';
import 'chart_kit_tooltip_style.dart';

/// The tooltip card of stop [index], placed clear of every mark of that stop
/// and inside the chart box, fading in over [ChartKitMotion.quick].
/// [direction] is the ambient text direction, restored for the card's text
/// because the plot itself is forced left to right.
final class ChartKitTooltipLayer extends StatelessWidget {
  const ChartKitTooltipLayer({
    required this.layout,
    required this.stop,
    required this.index,
    required this.look,
    required this.style,
    required this.margin,
    required this.motion,
    required this.direction,
    required this.builder,
    this.showsMarker = false,
    super.key,
  });

  final ChartKitPlotLayout layout;
  final ChartKitStop stop;
  final int index;
  final ChartKitLook look;
  final ChartKitTooltipStyle style;
  final double margin;
  final ChartKitMotion motion;
  final TextDirection direction;
  final Widget Function(BuildContext context, int index) builder;

  /// Whether the selected marks are drawn enlarged, which they must be
  /// cleared of too.
  final bool showsMarker;

  @override
  Widget build(BuildContext context) {
    final marks = [for (final m in stop.marks) layout.offsetOf(m.point)];
    return IgnorePointer(
      child: ChartKitFadeIn(
        key: ValueKey('tooltip.$index'),
        motion: motion,
        duration: motion.quick,
        builder: (context, t) => Opacity(
          opacity: t,
          child: CustomSingleChildLayout(
            delegate: ChartKitTooltipLayout(
              anchor: marks.isEmpty
                  ? Offset(layout.xOf(stop.x), layout.plot.center.dy)
                  : marks.first,
              margin: margin,
              marks: marks,
              markRadius: showsMarker
                  ? ChartKitSelectionPainter.reachOf(look)
                  : 0,
              band: look.tooltipBand,
            ),
            child: Directionality(
              textDirection: direction,
              child: ChartKitTooltip(
                style: style,
                child: builder(context, index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
