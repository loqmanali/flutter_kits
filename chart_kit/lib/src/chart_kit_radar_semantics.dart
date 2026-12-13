import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

import 'chart_kit_radar_geometry.dart';

/// One focusable semantics node per data set, standing on its polygon, read
/// in the caller's order; or, when [vertexLabelOf] is given, one per vertex
/// (data set by data set, axis by axis) standing on the corner instead. The
/// text is the caller's; activating a node selects its data set or vertex.
/// Paints and hit-tests nothing.
final class ChartKitRadarSemantics extends StatelessWidget {
  const ChartKitRadarSemantics({
    required this.geometry,
    required this.labelOf,
    required this.onSelect,
    this.vertexLabelOf,
    this.onSelectVertex,
    super.key,
  });

  final ChartKitRadarGeometry geometry;

  /// Null or empty leaves the data set without a node.
  final String? Function(int dataSet) labelOf;
  final ValueChanged<int> onSelect;

  /// Null keeps the per-data-set nodes; else null or empty leaves that vertex
  /// without a node.
  final String? Function(int dataSet, int axis)? vertexLabelOf;
  final void Function(int dataSet, int axis)? onSelectVertex;

  @override
  Widget build(BuildContext context) {
    final reach = geometry.style.semanticsReach;
    final perVertex = vertexLabelOf;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (geometry.isDrawable && perVertex != null)
            for (var d = 0; d < geometry.vertices.length; d++)
              for (var a = 0; a < geometry.vertices[d].length; a++)
                if ((perVertex(d, a) ?? '') case final label
                    when label.isNotEmpty)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: geometry.vertices[d][a],
                      width: reach,
                      height: reach,
                    ),
                    child: Semantics(
                      container: true,
                      button: true,
                      label: label,
                      sortKey: OrdinalSortKey(
                        (d * geometry.axisCount + a).toDouble(),
                      ),
                      onTap: () => onSelectVertex?.call(d, a),
                      child: const SizedBox.expand(),
                    ),
                  ),
          if (geometry.isDrawable && perVertex == null)
            for (var i = 0; i < geometry.fills.length; i++)
              if ((labelOf(i) ?? '') case final label when label.isNotEmpty)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: geometry.fills[i].getBounds().center,
                    width: math.max(geometry.fills[i].getBounds().width, reach),
                    height: math.max(
                      geometry.fills[i].getBounds().height,
                      reach,
                    ),
                  ),
                  child: Semantics(
                    container: true,
                    button: true,
                    label: label,
                    sortKey: OrdinalSortKey(i.toDouble()),
                    onTap: () => onSelect(i),
                    child: const SizedBox.expand(),
                  ),
                ),
        ],
      ),
    );
  }
}
