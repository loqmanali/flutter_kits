import 'package:flutter/widgets.dart';

import 'chart_kit_annotation_geometry.dart';
import 'chart_kit_annotations.dart';
import 'chart_kit_plot_layout.dart';

/// The labels of the reference lines, each inside the plot rectangle (so
/// clear of the axis figures and titles, which stand outside it) and moved
/// the least that keeps it whole.
final class ChartKitAnnotationLabels extends StatelessWidget {
  const ChartKitAnnotationLabels({
    required this.layout,
    required this.direction,
    super.key,
  });

  final ChartKitPlotLayout layout;

  /// The ambient direction, restored for the label's own text.
  final TextDirection direction;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    return Directionality(
      textDirection: direction,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final line in layout.axes.annotations?.lines ?? const [])
            if (line.hasLabel && layout.segmentOf(line) != null)
              CustomSingleChildLayout(
                delegate: _LabelDelegate(
                  segment: layout.segmentOf(line)!,
                  placement: line.placement,
                  axis: line.axis,
                  plot: layout.plot,
                ),
                child:
                    line.label ??
                    Text(line.text!, style: base.merge(line.textStyle)),
              ),
        ],
      ),
    );
  }
}

final class _LabelDelegate extends SingleChildLayoutDelegate {
  const _LabelDelegate({
    required this.segment,
    required this.placement,
    required this.axis,
    required this.plot,
  });

  final ({Offset a, Offset b}) segment;
  final ChartKitLabelPlacement placement;
  final Axis axis;
  final Rect plot;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(plot.size);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final a = segment.a;
    final Offset at;
    if (axis == Axis.horizontal) {
      at = switch (placement) {
        ChartKitLabelPlacement.start => Offset(plot.left, a.dy - child.height),
        ChartKitLabelPlacement.end => Offset(
          plot.right - child.width,
          a.dy - child.height,
        ),
        ChartKitLabelPlacement.above => Offset(
          plot.center.dx - child.width / 2,
          a.dy - child.height,
        ),
        ChartKitLabelPlacement.below => Offset(
          plot.center.dx - child.width / 2,
          a.dy,
        ),
      };
    } else {
      at = switch (placement) {
        ChartKitLabelPlacement.start => Offset(a.dx, plot.top),
        ChartKitLabelPlacement.end => Offset(a.dx, plot.bottom - child.height),
        ChartKitLabelPlacement.above => Offset(
          a.dx - child.width / 2,
          plot.top,
        ),
        ChartKitLabelPlacement.below => Offset(
          a.dx - child.width / 2,
          plot.bottom - child.height,
        ),
      };
    }
    return Offset(
      at.dx.clamp(
        plot.left,
        plot.left + (plot.width - child.width).clamp(0, double.infinity),
      ),
      at.dy.clamp(
        plot.top,
        plot.top + (plot.height - child.height).clamp(0, double.infinity),
      ),
    );
  }

  @override
  bool shouldRelayout(_LabelDelegate old) =>
      old.segment != segment ||
      old.placement != placement ||
      old.axis != axis ||
      old.plot != plot;
}
