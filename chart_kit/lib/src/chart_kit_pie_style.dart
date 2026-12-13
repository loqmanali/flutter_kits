import 'package:flutter/foundation.dart' show immutable;

/// Where a pie chart writes its section labels.
enum ChartKitPieLabelPlacement {
  /// No labels.
  none,

  /// Inside the section, only where the text fits whole; a section too small
  /// for its label goes without (the text is never shortened).
  inside,

  /// Beside the pie, joined to its section by a leader line; wrapped, stacked
  /// per side and pushed apart so they neither overlap nor leave the box.
  outside,
}

/// A pie chart's own geometry, in logical pixels. Passed to the chart as an
/// optional parameter.
@immutable
final class ChartKitPieStyle {
  const ChartKitPieStyle({
    this.gap = 2,
    this.cornerRadius = 0,
    this.selectedGrow = 6,
    this.leaderLength = 16,
    this.leaderWidth = 1,
    this.labelGap = 4,
    this.labelSpacing = 2,
    this.labelMaxWidthFraction = .3,
    this.insideLabelPadding = 2,
    this.semanticsReach = 24,
  });

  /// Constant width of the strip between two neighbouring sections, whatever
  /// the radius (the edges are parallel, not radial). A single section has none.
  final double gap;

  /// Rounds every corner of a section (0 keeps them sharp).
  final double cornerRadius;

  /// How much the selected section's outer radius grows.
  final double selectedGrow;

  /// Outside labels: the leader's radial run beyond the pie.
  final double leaderLength;
  final double leaderWidth;

  /// Outside labels: room between the leader's end and the text.
  final double labelGap;

  /// Outside labels: least vertical room between two labels of one side.
  final double labelSpacing;

  /// Outside labels wrap at this share of the chart's width.
  final double labelMaxWidthFraction;

  /// Inside labels keep this far from the section's edges.
  final double insideLabelPadding;

  /// The least size of a section's semantics node.
  final double semanticsReach;

  @override
  bool operator ==(Object other) =>
      other is ChartKitPieStyle &&
      other.gap == gap &&
      other.cornerRadius == cornerRadius &&
      other.selectedGrow == selectedGrow &&
      other.leaderLength == leaderLength &&
      other.leaderWidth == leaderWidth &&
      other.labelGap == labelGap &&
      other.labelSpacing == labelSpacing &&
      other.labelMaxWidthFraction == labelMaxWidthFraction &&
      other.insideLabelPadding == insideLabelPadding &&
      other.semanticsReach == semanticsReach;

  @override
  int get hashCode => Object.hash(
    gap,
    cornerRadius,
    selectedGrow,
    leaderLength,
    leaderWidth,
    labelGap,
    labelSpacing,
    labelMaxWidthFraction,
    insideLabelPadding,
    semanticsReach,
  );
}
