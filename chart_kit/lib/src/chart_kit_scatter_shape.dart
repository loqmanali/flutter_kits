import 'dart:math' as math;
import 'dart:ui' show Offset;

/// The mark of a scatter point. A circle is drawn as one round-capped point
/// pass per bucket; the others as one filled path per bucket.
enum ChartKitScatterShape {
  circle,
  square,
  diamond,
  triangle;

  static final double _half = math.sqrt(3) / 2;

  /// The polygon's corners round [center], [radius] being the half-extent of
  /// a square, the reach of a diamond and the circumradius of an
  /// upward-pointing triangle. A circle has none (empty).
  List<Offset> vertices(Offset center, double radius) {
    final x = center.dx;
    final y = center.dy;
    return switch (this) {
      circle => const [],
      square => [
        Offset(x - radius, y - radius),
        Offset(x + radius, y - radius),
        Offset(x + radius, y + radius),
        Offset(x - radius, y + radius),
      ],
      diamond => [
        Offset(x, y - radius),
        Offset(x + radius, y),
        Offset(x, y + radius),
        Offset(x - radius, y),
      ],
      triangle => [
        Offset(x, y - radius),
        Offset(x + radius * _half, y + radius / 2),
        Offset(x - radius * _half, y + radius / 2),
      ],
    };
  }
}
