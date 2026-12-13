import 'package:flutter/widgets.dart';

import 'chart_kit_axis_label.dart';
import 'chart_kit_label_step.dart';
import 'chart_kit_plot_layout.dart';

/// Places the caller's axis labels. [direction] is the ambient text
/// direction, restored for the label glyphs because the plot itself is
/// forced left to right.
///
/// A bottom label that names its text is measured as painted, kept whole
/// inside the box, and stepped so neighbours keep [gap] between them.
final class ChartKitAxisLabels extends StatelessWidget {
  const ChartKitAxisLabels({
    required this.layout,
    required this.direction,
    this.gap = 8,
    super.key,
  });

  final ChartKitPlotLayout layout;
  final TextDirection direction;
  final double gap;

  /// The labels that stay, each with the left edge and width it is drawn at
  /// (a null width is a label placed as given).
  List<({ChartKitAxisLabel label, double left, double? width})> _placed(
    BuildContext context,
  ) {
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    final measured = <({ChartKitAxisLabel label, Rect rect})>[];
    final plain = <ChartKitAxisLabel>[];
    final axes = layout.axes;
    final labels = layout.windowed && axes.xLabelsFor != null
        ? axes.xLabelsFor!(layout.minX, layout.maxX)
        : axes.xLabels;
    for (final label in labels) {
      if (!layout.showsX(label.value)) continue;
      final text = label.text;
      if (text == null) {
        plain.add(label);
        continue;
      }
      final painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(label.textStyle)),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final width = painter.width.ceilToDouble();
      painter.dispose();
      final centre = layout.xOf(label.value);
      final left = (centre - width / 2).clamp(
        0.0,
        (layout.size.width - width).clamp(0.0, double.infinity),
      );
      measured.add((label: label, rect: Rect.fromLTWH(left, 0, width, 1)));
    }
    measured.sort((a, b) => a.rect.left.compareTo(b.rect.left));
    final kept = chartKitLabelStep([for (final m in measured) m.rect], gap);
    return [
      for (final label in plain)
        (label: label, left: layout.xOf(label.value), width: null),
      for (final i in kept)
        (
          label: measured[i].label,
          left: measured[i].rect.left,
          width: measured[i].rect.width,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final axes = layout.axes;
    final yLabel = axes.yLabel;
    return Directionality(
      textDirection: direction,
      child: Stack(
        children: [
          if (yLabel != null)
            for (final value in layout.yTicks)
              Positioned(
                top: layout.yOf(value),
                left: layout.yAtEnd
                    ? layout.plot.right
                    : layout.titleInsets.left,
                width: axes.yLabelWidth,
                child: FractionalTranslation(
                  translation: Offset(0, axes.yLabelsAboveLine ? -1 : -.5),
                  child: Align(
                    heightFactor: 1,
                    alignment: layout.yAtEnd
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: yLabel(context, value),
                  ),
                ),
              ),
          for (final placed in _placed(context))
            if (placed.width == null)
              Positioned(
                top: layout.plot.bottom,
                left: placed.left,
                child: FractionalTranslation(
                  translation: const Offset(-.5, 0),
                  child: placed.label.child,
                ),
              )
            else
              Positioned(
                top: layout.plot.bottom,
                left: placed.left,
                width: placed.width,
                child: placed.label.child,
              ),
        ],
      ),
    );
  }
}
