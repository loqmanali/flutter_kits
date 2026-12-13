import 'package:flutter/foundation.dart' show immutable;

/// Which axes a pinch or the mouse wheel zooms. Off by default.
enum ChartKitZoom {
  /// No zoom gesture.
  none,

  /// The time axis only; the value axis stays put.
  x,

  /// Both axes.
  xy,
}

/// The part of the data a chart shows: visible x from [minX] to [maxX] and,
/// when set, visible y from [minY] to [maxY], in data units.
@immutable
final class ChartKitViewport {
  const ChartKitViewport({
    required this.minX,
    required this.maxX,
    this.minY,
    this.maxY,
  });

  final double minX;
  final double maxX;
  final double? minY;
  final double? maxY;

  double get spanX => maxX - minX;

  /// The y span, or null when the viewport leaves y alone.
  double? get spanY => minY == null || maxY == null ? null : maxY! - minY!;

  @override
  bool operator ==(Object other) =>
      other is ChartKitViewport &&
      other.minX == minX &&
      other.maxX == maxX &&
      other.minY == minY &&
      other.maxY == maxY;

  @override
  int get hashCode => Object.hash(minX, maxX, minY, maxY);

  @override
  String toString() => 'ChartKitViewport(x $minX..$maxX, y $minY..$maxY)';
}
