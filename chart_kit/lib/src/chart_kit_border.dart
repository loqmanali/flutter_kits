import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

/// Lines along the edges of the plot rectangle. Sides are logical: the plot
/// itself is always drawn left to right, so `start` is the physical left
/// edge under a left-to-right ambient direction and the physical right edge
/// under a right-to-left one, and `end` the other. `top` and `bottom` are
/// physical.
@immutable
final class ChartKitBorder {
  const ChartKitBorder({
    this.top = false,
    this.bottom = false,
    this.start = false,
    this.end = false,
    this.color,
    this.width,
  });

  /// All four sides.
  const ChartKitBorder.all({this.color, this.width})
    : top = true,
      bottom = true,
      start = true,
      end = true;

  final bool top;
  final bool bottom;
  final bool start;
  final bool end;

  /// Null is `ColorScheme.outline`.
  final Color? color;

  /// Null is the grid's width.
  final double? width;

  @override
  bool operator ==(Object other) =>
      other is ChartKitBorder &&
      other.top == top &&
      other.bottom == bottom &&
      other.start == start &&
      other.end == end &&
      other.color == color &&
      other.width == width;

  @override
  int get hashCode => Object.hash(top, bottom, start, end, color, width);
}
