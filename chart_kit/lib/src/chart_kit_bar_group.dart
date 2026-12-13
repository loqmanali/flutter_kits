import 'package:flutter/foundation.dart' show immutable;

import 'chart_kit_bar.dart';

/// Several rods standing side by side at one [x]: one stop, so a touch
/// selects the group and `ChartKitTouch.itemIndex` names the rod.
@immutable
final class ChartKitBarGroup {
  const ChartKitBarGroup(this.x, this.bars);
  final double x;
  final List<ChartKitBar> bars;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBarGroup &&
      other.x == x &&
      other.bars.length == bars.length &&
      [for (var i = 0; i < bars.length; i++) other.bars[i] == bars[i]]
          .every((same) => same);

  @override
  int get hashCode => Object.hash(x, bars.length);
}
