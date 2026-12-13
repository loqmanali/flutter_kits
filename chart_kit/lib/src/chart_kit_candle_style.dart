import 'package:flutter/foundation.dart' show immutable;

/// Candle geometry, in logical pixels. Colours are the caller's.
@immutable
final class ChartKitCandleStyle {
  const ChartKitCandleStyle({
    this.bodyWidth = 8,
    this.minBodyWidth = 1,
    this.slotFill = .8,
    this.bodyRadius = 1,
    this.wickWidth = 1.5,
    this.hollowUp = false,
    this.hollowBorder = 1.5,
    this.highlightPad = 3,
    this.highlightAlpha = .12,
  });

  /// The widest a body is; it narrows to [slotFill] of the room between two
  /// neighbouring candles, but never under [minBodyWidth].
  final double bodyWidth;
  final double minBodyWidth;
  final double slotFill;
  final double bodyRadius;

  /// A wick, and the line a flat (open equals close) candle draws.
  final double wickWidth;

  /// Up candles are an outline of [hollowBorder] instead of a fill.
  final bool hollowUp;
  final double hollowBorder;

  /// The selected candle's column: this much wider than the body each side,
  /// in the ambient `onSurfaceVariant` at [highlightAlpha].
  final double highlightPad;
  final double highlightAlpha;
}
