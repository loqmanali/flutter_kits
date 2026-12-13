import 'package:flutter/foundation.dart' show immutable;

import 'chart_kit_appearance.dart';

/// Every number of one appearance, in logical pixels. Colours are never
/// here: they come from the caller and the ambient `ColorScheme`.
///
/// A null [lineWidth] / [dotDiameter] leaves the series' own value standing
/// (classic); a number overrides it.
@immutable
final class ChartKitLook {
  const ChartKitLook({
    this.lineWidth,
    this.secondaryLineWidth,
    this.secondaryDash = const [],
    this.hollowSecondary = false,
    this.dotDiameter,
    this.dotHalo = 0,
    this.hollowBorder = 2,
    this.selectedDotDiameter = 12,
    this.selectedRing = 0,
    this.selectedHalo = 0,
    this.selectedHaloAlpha = .18,
    this.selectedHaloAlphaDark = .28,
    this.cursorWidth = 1,
    this.cursorDash = const [3, 3],
    this.cursorAlpha = 1,
    this.gridDash,
    this.tooltipBand = false,
    this.capsuleWidth = 12,
    this.capsuleLabelRadius = 6,
    this.capsuleLabelGap = 4,
    this.capsuleLabelPadding = 4,
    this.stripGap = 6,
    this.stripMinHeight = 48,
    this.stripRadius = 12,
    this.denseAfter = 20,
    this.denseDotDiameter,
    this.denseSecondaryDash,
    this.capsuleCrowdedFrom = 3,
    this.capsuleCrowdedWidth = 8,
  });

  /// First series, then every other series, when the look sets them.
  final double? lineWidth;
  final double? secondaryLineWidth;

  /// Dash then gap for series after the first; empty is solid.
  final List<double> secondaryDash;

  /// Series after the first draw surface-filled dots with a coloured ring.
  final bool hollowSecondary;
  final double? dotDiameter;

  /// Ring of the surface colour around every dot.
  final double dotHalo;
  final double hollowBorder;

  final double selectedDotDiameter;

  /// A surface-coloured ring around the selected dot, then a translucent halo
  /// of the mark's own colour outside it.
  final double selectedRing;
  final double selectedHalo;
  final double selectedHaloAlpha;
  final double selectedHaloAlphaDark;

  /// The vertical rule through the selected stop, full plot height.
  final double cursorWidth;
  final List<double> cursorDash;
  final double cursorAlpha;

  /// Overrides the grid's dash (dotted for hairline); null keeps the theme's.
  final List<double>? gridDash;

  /// Tooltip prefers the free band between the selected stop's marks.
  final bool tooltipBand;

  final double capsuleWidth;
  final double capsuleLabelRadius;
  final double capsuleLabelGap;
  final double capsuleLabelPadding;

  final double stripGap;
  final double stripMinHeight;
  final double stripRadius;

  /// A view holding more points than [denseAfter] is dense: its dots take
  /// [denseDotDiameter] and a dashed series takes [denseSecondaryDash]. A
  /// null leaves the ordinary number standing (classic sets none). Marks are
  /// only made smaller, never dropped, merged or averaged.
  final int denseAfter;
  final double? denseDotDiameter;
  final List<double>? denseSecondaryDash;

  /// Capsules narrow to [capsuleCrowdedWidth] once [capsuleCrowdedFrom] or
  /// more readings share one day slot.
  final int capsuleCrowdedFrom;
  final double capsuleCrowdedWidth;

  /// The default values for [appearance].
  static ChartKitLook defaultsFor(ChartKitAppearance appearance) =>
      switch (appearance) {
        ChartKitAppearance.classic => const ChartKitLook(selectedRing: 2),
        ChartKitAppearance.hairline ||
        ChartKitAppearance.capsule => const ChartKitLook(
          lineWidth: 2.5,
          secondaryLineWidth: 2,
          secondaryDash: [6, 4],
          hollowSecondary: true,
          dotDiameter: 10,
          dotHalo: 2,
          selectedDotDiameter: 14,
          selectedHalo: 7,
          cursorDash: [],
          gridDash: [1, 3],
          tooltipBand: true,
          denseDotDiameter: 8,
          denseSecondaryDash: [4, 3],
        ),
        ChartKitAppearance.stage => const ChartKitLook(
          lineWidth: 2.5,
          secondaryLineWidth: 2.5,
          secondaryDash: [6, 4],
          dotDiameter: 10,
          dotHalo: 2,
          selectedDotDiameter: 16,
          selectedHalo: 8,
          selectedHaloAlpha: .25,
          selectedHaloAlphaDark: .25,
          cursorDash: [4, 3],
          cursorAlpha: .7,
          gridDash: [],
          denseDotDiameter: 8,
          denseSecondaryDash: [4, 3],
        ),
      };
}
