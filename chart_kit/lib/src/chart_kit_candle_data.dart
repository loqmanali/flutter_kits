import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;

/// One candle: the [open] and [close] of a period at [x], and the [high] and
/// [low] it reached. The body runs from [open] to [close]; the wick from
/// [low] to [high]. Up when [close] is at or above [open].
///
/// The constructor asserts `high >= max(open, close)`, `low <= min(open,
/// close)` and no NaN, in debug. [ChartKitCandle.unchecked] is for
/// data that cannot be vouched for: the drawing then reads [top] and
/// [bottom], which widen the wick to cover the body, and skips a candle that
/// is not [isDrawable].
@immutable
final class ChartKitCandle {
  const ChartKitCandle(this.x, this.open, this.high, this.low, this.close)
    : assert(
        x + open + high + low + close == x + open + high + low + close,
        'a candle must not hold NaN',
      ),
      assert(
        high >= open && high >= close,
        'high must be at or above open and close',
      ),
      assert(
        low <= open && low <= close,
        'low must be at or below open and close',
      );

  const ChartKitCandle.unchecked(
    this.x,
    this.open,
    this.high,
    this.low,
    this.close,
  );

  final double x;
  final double open;
  final double high;
  final double low;
  final double close;

  bool get isUp => close >= open;
  bool get isFlat => open == close;
  bool get isDrawable =>
      x.isFinite &&
      open.isFinite &&
      high.isFinite &&
      low.isFinite &&
      close.isFinite;

  /// The wick's upper end: [high], never under the body.
  double get top => math.max(high, math.max(open, close));

  /// The wick's lower end: [low], never over the body.
  double get bottom => math.min(low, math.min(open, close));

  @override
  bool operator ==(Object other) =>
      other is ChartKitCandle &&
      other.x == x &&
      other.open == open &&
      other.high == high &&
      other.low == low &&
      other.close == close;

  @override
  int get hashCode => Object.hash(x, open, high, low, close);
}
