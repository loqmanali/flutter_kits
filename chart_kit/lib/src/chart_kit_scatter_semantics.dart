import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

import 'chart_kit_plot_layout.dart';
import 'chart_kit_scatter_model.dart';
import 'chart_kit_window.dart';

/// One focusable semantics node per drawable point, standing on it, read by
/// x then y. The text is the caller's ([labelOf], by flat index); activating
/// a node selects the point. Paints and hit-tests nothing.
final class ChartKitScatterSemantics extends StatelessWidget {
  const ChartKitScatterSemantics({
    required this.model,
    required this.layout,
    required this.reach,
    required this.labelOf,
    required this.onSelect,
    super.key,
  });

  final ChartKitScatterModel model;
  final ChartKitPlotLayout layout;

  /// The least a node measures across.
  final double reach;
  final String Function(int index) labelOf;
  final ValueChanged<int> onSelect;

  /// Where the node of point [index] stands.
  Rect rectFor(int index) => Rect.fromCenter(
    center: Offset(layout.xOf(model.xs[index]), layout.yOf(model.ys[index])),
    width: math.max(reach, model.radii[index] * 2),
    height: math.max(reach, model.radii[index] * 2),
  );

  /// The reading ranks given a node: all, or those in a zoomed window.
  Iterable<int> get _ranks {
    final w = layout.windowed
        ? chartKitWindowOf(
            model.order.length,
            (i) => model.xs[model.order[i]],
            layout.minX,
            layout.maxX,
            margin: 0,
          )
        : null;
    return [
      for (var r = w?.start ?? 0; r < (w?.end ?? model.order.length); r++) r,
    ];
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        for (final rank in _ranks)
          Positioned.fromRect(
            rect: rectFor(model.order[rank]),
            child: Semantics(
              container: true,
              button: true,
              label: labelOf(model.order[rank]),
              sortKey: OrdinalSortKey(rank.toDouble()),
              onTap: () => onSelect(model.order[rank]),
              child: const SizedBox.expand(),
            ),
          ),
      ],
    ),
  );
}
