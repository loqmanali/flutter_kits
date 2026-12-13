import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;

/// Scatter geometry, in logical pixels. Colours are never here: they come
/// from the series and the ambient `ColorScheme`.
@immutable
final class ChartKitScatterStyle {
  const ChartKitScatterStyle({
    this.hitRadius = 24,
    this.selectedRing = 2,
    this.selectedHalo = 6,
    this.selectedHaloAlpha = .2,
    this.semanticsReach = 24,
  });

  /// How near (centre to finger) a touch must be to select a point; a larger
  /// mark is selected by its own radius instead.
  final double hitRadius;

  /// Surface-coloured ring round the selected mark, then a translucent halo
  /// of its own colour outside it.
  final double selectedRing;
  final double selectedHalo;
  final double selectedHaloAlpha;

  /// The least a point's semantics node measures across.
  final double semanticsReach;

  /// A bubble radius proportional to the square root of [value]'s place in
  /// `min..max` (area carries the value), from [minRadius] to [maxRadius].
  static double bubbleRadius(
    double value, {
    required double min,
    required double max,
    required double minRadius,
    required double maxRadius,
  }) {
    final t = max == min ? 1.0 : ((value - min) / (max - min)).clamp(0.0, 1.0);
    return minRadius + (maxRadius - minRadius) * math.sqrt(t);
  }
}
