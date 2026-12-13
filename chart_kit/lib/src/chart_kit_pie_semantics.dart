import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

import 'chart_kit_pie_geometry.dart';

/// One focusable semantics node per section, standing on its outline, read in
/// the caller's order. The text is the caller's; activating a node selects
/// the section. Paints and hit-tests nothing.
final class ChartKitPieSemantics extends StatelessWidget {
  const ChartKitPieSemantics({
    required this.geometry,
    required this.labelOf,
    required this.onSelect,
    super.key,
  });

  final ChartKitPieGeometry geometry;

  /// Null or empty leaves the section without a node.
  final String? Function(int index) labelOf;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final reach = geometry.style.semanticsReach;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < geometry.arcs.length; i++)
            if ((labelOf(geometry.arcs[i].index) ?? '') case final label
                when label.isNotEmpty)
              Positioned.fromRect(
                rect: _rect(geometry.paths[i].getBounds(), reach),
                child: Semantics(
                  container: true,
                  button: true,
                  label: label,
                  sortKey: OrdinalSortKey(geometry.arcs[i].index.toDouble()),
                  onTap: () => onSelect(geometry.arcs[i].index),
                  child: const SizedBox.expand(),
                ),
              ),
        ],
      ),
    );
  }

  static Rect _rect(Rect r, double reach) => Rect.fromCenter(
    center: r.center,
    width: math.max(r.width, reach),
    height: math.max(r.height, reach),
  );
}
