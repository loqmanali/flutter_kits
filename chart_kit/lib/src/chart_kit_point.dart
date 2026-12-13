/// One sample of a series. A point whose x or y is NaN or infinite is a
/// **gap**: the series breaks there (no line across it, no dot, not a stop).
final class ChartKitPoint {
  const ChartKitPoint(this.x, this.y);

  /// A break in the series at [x].
  const ChartKitPoint.gap(this.x) : y = double.nan;
  final double x;
  final double y;

  /// Whether this point holds no value (NaN or infinite x or y).
  bool get isGap => !x.isFinite || !y.isFinite;

  // NaN equals NaN here, so a series with gaps compares equal to itself and
  // an equal rebuild does not restart the drawing.
  @override
  bool operator ==(Object other) =>
      other is ChartKitPoint &&
      (other.x == x || (x.isNaN && other.x.isNaN)) &&
      (other.y == y || (y.isNaN && other.y.isNaN));

  @override
  int get hashCode => Object.hash(x, y);
}
