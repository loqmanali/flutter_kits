import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

import 'chart_kit_plot_layout.dart';
import 'chart_kit_stop.dart';
import 'chart_kit_window.dart';

/// One focusable semantics node per stop, standing on its marks, read in
/// time order whatever the ambient direction. The text is the caller's
/// ([labelOf]); activating a node selects the stop ([onSelect]). Paints and
/// hit-tests nothing.
final class ChartKitPointSemantics extends StatelessWidget {
  const ChartKitPointSemantics({
    required this.layout,
    required this.stops,
    required this.labelOf,
    required this.onSelect,
    super.key,
  });

  /// The widest a node is (and the height it adds above and below its marks).
  static const double reach = 24;

  final ChartKitPlotLayout layout;
  final List<ChartKitStop> stops;
  final String Function(int stop) labelOf;
  final ValueChanged<int> onSelect;

  /// Where the node of stop [index] stands: centred on its x, covering its
  /// marks, no wider than the room its neighbours leave.
  Rect rectFor(int index) {
    final x = layout.xOf(stops[index].x);
    var room = reach;
    for (final next in [index - 1, index + 1]) {
      if (next < 0 || next >= stops.length) continue;
      room = math.min(room, (layout.xOf(stops[next].x) - x).abs());
    }
    final width = math.max(room, 4.0);
    final ys = [for (final m in stops[index].marks) layout.yOf(m.point.y)];
    final top = ys.isEmpty ? layout.data.center.dy : ys.reduce(math.min);
    final bottom = ys.isEmpty ? top : ys.reduce(math.max);
    return Rect.fromLTRB(
      x - width / 2,
      top - reach / 2,
      x + width / 2,
      bottom + reach / 2,
    );
  }

  /// A zoomed chart gives nodes to the stops in its window only.
  Iterable<int> get _indices {
    final r =
        (layout.windowed
            ? chartKitWindowOf(
                stops.length,
                (i) => stops[i].x,
                layout.minX,
                layout.maxX,
              )
            : null) ??
        (start: 0, end: stops.length);
    return [for (var i = r.start; i < r.end; i++) i];
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        for (final i in _indices)
          if (layout.showsX(stops[i].x))
            Positioned.fromRect(
              rect: rectFor(i),
              child: Semantics(
                container: true,
                button: true,
                label: labelOf(i),
                sortKey: OrdinalSortKey(i.toDouble()),
                onTap: () => onSelect(i),
                child: const SizedBox.expand(),
              ),
            ),
      ],
    ),
  );
}
