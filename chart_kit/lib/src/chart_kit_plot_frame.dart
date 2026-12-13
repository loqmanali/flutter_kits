import 'package:material_ui/material_ui.dart';

import 'chart_kit_annotation_labels.dart';
import 'chart_kit_appearance.dart';
import 'chart_kit_axis_labels.dart';
import 'chart_kit_axis_titles_layer.dart';
import 'chart_kit_entrance.dart';
import 'chart_kit_grid_painter.dart';
import 'chart_kit_motion.dart';
import 'chart_kit_plot_layout.dart';
import 'chart_kit_theme.dart';

/// What stands still round a chart's own drawing: the grid and the drawing
/// in one fading layer (clipped to the plot when asked, or while zoomed),
/// then the axis figures, the reference-line labels and the axis titles.
final class ChartKitPlotFrame extends StatelessWidget {
  const ChartKitPlotFrame({
    required this.layout,
    required this.content,
    required this.appearance,
    required this.motion,
    required this.direction,
    required this.excludeFigures,
    this.dataKey,
    super.key,
  });

  final ChartKitPlotLayout layout;

  /// The chart's own drawing.
  final Widget content;
  final ChartKitAppearance appearance;
  final ChartKitMotion motion;

  /// The ambient direction, restored for the label glyphs.
  final TextDirection direction;

  /// The point nodes say the dates and values; the figures round the plot
  /// would read them a second time.
  final bool excludeFigures;
  final Object? dataKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final geometry = ChartKitTheme.of(context);
    final look = geometry.look(appearance);
    final axes = layout.axes;
    return Stack(
      fit: StackFit.expand,
      children: [
        ChartKitEntrance(
          key: ValueKey(dataKey),
          appearance: appearance,
          motion: motion,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: ChartKitGridPainter(
                layout: layout,
                color: axes.gridColor ?? scheme.outlineVariant,
                width: axes.gridWidth ?? geometry.gridWidth,
                dash: axes.gridDash ?? look.gridDash ?? geometry.gridDash,
                borderColor: scheme.outline,
              ),
              child: axes.clipToPlot || layout.windowed
                  ? ClipRect(clipper: _PlotClipper(layout.plot), child: content)
                  : content,
            ),
          ),
        ),
        ExcludeSemantics(
          excluding: excludeFigures,
          child: ChartKitAxisLabels(
            layout: layout,
            direction: direction,
            gap: geometry.axisLabelGap,
          ),
        ),
        if (axes.annotations != null)
          ChartKitAnnotationLabels(layout: layout, direction: direction),
        if (axes.titles != null)
          ChartKitAxisTitlesLayer(
            layout: layout,
            titles: axes.titles!,
            direction: direction,
          ),
      ],
    );
  }
}

final class _PlotClipper extends CustomClipper<Rect> {
  const _PlotClipper(this.plot);

  final Rect plot;

  @override
  Rect getClip(Size size) => plot;

  @override
  bool shouldReclip(_PlotClipper old) => old.plot != plot;
}
