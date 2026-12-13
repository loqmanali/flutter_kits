import 'package:flutter/foundation.dart' show immutable;

/// The shape of a radar chart's grid rings.
enum ChartKitRadarGridShape {
  /// Straight lines between the axes (a spider web).
  polygon,

  /// True circles.
  circle,
}

/// A radar chart's own geometry, in logical pixels. Passed to the chart as an
/// optional parameter.
@immutable
final class ChartKitRadarStyle {
  const ChartKitRadarStyle({
    this.gridWidth = 1,
    this.axisWidth = 1,
    this.strokeWidth = 2,
    this.selectedStrokeBoost = 1.5,
    this.vertexRadius = 3,
    this.selectedVertexRadius = 6,
    this.vertexRingWidth = 1.5,
    this.titleGap = 6,
    this.titleMaxWidthFraction = .28,
    this.hitRadius = 24,
    this.semanticsReach = 24,
  });

  final double gridWidth;
  final double axisWidth;

  /// A data set's outline, unless it states its own.
  final double strokeWidth;

  /// Extra outline width of the selected data set.
  final double selectedStrokeBoost;

  /// Dots on the selected data set's vertices, and the selected vertex's.
  final double vertexRadius;
  final double selectedVertexRadius;
  final double vertexRingWidth;

  /// Room between an axis's end and its title.
  final double titleGap;

  /// Titles wrap at this share of the chart's width.
  final double titleMaxWidthFraction;

  /// A touch within this distance of a vertex selects the vertex.
  final double hitRadius;
  final double semanticsReach;

  @override
  bool operator ==(Object other) =>
      other is ChartKitRadarStyle &&
      other.gridWidth == gridWidth &&
      other.axisWidth == axisWidth &&
      other.strokeWidth == strokeWidth &&
      other.selectedStrokeBoost == selectedStrokeBoost &&
      other.vertexRadius == vertexRadius &&
      other.selectedVertexRadius == selectedVertexRadius &&
      other.vertexRingWidth == vertexRingWidth &&
      other.titleGap == titleGap &&
      other.titleMaxWidthFraction == titleMaxWidthFraction &&
      other.hitRadius == hitRadius &&
      other.semanticsReach == semanticsReach;

  @override
  int get hashCode => Object.hash(
    gridWidth,
    axisWidth,
    strokeWidth,
    selectedStrokeBoost,
    vertexRadius,
    selectedVertexRadius,
    vertexRingWidth,
    titleGap,
    titleMaxWidthFraction,
    hitRadius,
    semanticsReach,
  );
}
