import 'package:flutter/painting.dart';

/// One chip design's own measurements, handed in by the host.
///
/// **The kit draws the shape; it never states one.** A [ChipKitMetrics] is a
/// plain bag of numbers with no opinion of its own, so the host can build one
/// from its own spacing and radius tokens. A host with several chip designs
/// passes several `const` values.
final class ChipKitMetrics {
  const ChipKitMetrics({
    required this.radius,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.gap,
    required this.restFillOpacity,
    required this.restOutlineOpacity,
    required this.fillDuration,
    required this.iconGap,
    required this.badgeRadius,
    required this.badgeInsetHorizontal,
    required this.badgeInsetVertical,
    required this.contentHeight,
    this.contentWidth,
    this.restShadow = const [],
  });

  /// The pill's own corner. `999` reads as a full stadium.
  final double radius;

  /// The room either side of the word, and above and below it.
  final double horizontalPadding;
  final double verticalPadding;

  /// Between chips, across and down a `Wrap`.
  final double gap;

  /// Behind an unchosen chip, and on its edge. `1` (fully opaque) is a valid
  /// value — it says "no alpha" without the primitive needing a branch for
  /// it, since a colour's own alpha channel already carries that case.
  final double restFillOpacity;
  final double restOutlineOpacity;

  /// How long the fill takes to arrive when selection changes.
  final Duration fillDuration;

  /// Between a chip's mark and its word, and between its word and its badge.
  final double iconGap;

  /// The pill a count sits in beside a label.
  final double badgeRadius;
  final double badgeInsetHorizontal;
  final double badgeInsetVertical;

  /// What the word inside has to stand in for the chip itself to clear a
  /// fingertip: the comfortable floor a host's touch-target token states,
  /// less the padding above and below it. This is a floor, never a height —
  /// a badge, an icon, or a long label at a large text scale may still push
  /// the chip taller.
  final double contentHeight;

  /// The word's own floor across, so a short answer is still a pill rather
  /// than a square. Null where the host's own design never stated one — a
  /// chip that sizes to its content is not a defect a floor has to fix.
  final double? contentWidth;

  /// The shadow a rest (unselected) chip casts. Empty paints none.
  final List<BoxShadow> restShadow;
}
