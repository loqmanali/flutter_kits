/// How a series' points are joined.
enum ChartKitLineShape {
  /// Straight segments between readings (the default).
  straight,

  /// A smooth curve through every point that never overshoots its
  /// neighbours' range (monotone cubic, Steffen). It draws values between
  /// readings that the data does not hold.
  monotoneCurve,

  /// Holds the next value from the earlier point's x: the step stands on the
  /// earlier x (d3's step-before).
  stepBefore,

  /// Holds each value until the next point's x (d3's step-after).
  stepAfter,

  /// Steps halfway between two points (d3's step).
  stepMiddle,
}
