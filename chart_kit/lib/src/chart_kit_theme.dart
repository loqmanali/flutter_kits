import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'chart_kit_appearance.dart';
import 'chart_kit_candle_style.dart';
import 'chart_kit_look.dart';
import 'chart_kit_pie_style.dart';
import 'chart_kit_radar_style.dart';
import 'chart_kit_scatter_style.dart';

/// The kit's own geometry. Optional: [defaults] applies when a theme carries
/// none. A caller states its own numbers on the specs; these fill the gaps.
@immutable
final class ChartKitTheme extends ThemeExtension<ChartKitTheme> {
  const ChartKitTheme({
    this.strokeWidth = 2,
    this.gridWidth = 1,
    this.gridDash = const [4, 4],
    this.tooltipRadius = 4,
    this.tooltipBorderWidth = 1,
    this.tooltipPadding = const EdgeInsets.all(8),
    this.tooltipMargin = 8,
    this.axisLabelGap = 8,
    this.looks = const {},
    this.pieStyle,
    this.radarStyle,
    this.scatterStyle,
    this.candleStyle,
  });

  static const defaults = ChartKitTheme();

  final double strokeWidth;
  final double gridWidth;

  /// Dash then gap, in logical pixels. Empty draws a solid rule.
  final List<double> gridDash;
  final double tooltipRadius;
  final double tooltipBorderWidth;
  final EdgeInsets tooltipPadding;

  /// Gap between a tooltip and the mark it speaks of.
  final double tooltipMargin;

  /// The least room kept between two neighbouring labels of the bottom axis;
  /// labels are stepped (every 2nd, 3rd, ...) until they keep it.
  final double axisLabelGap;

  /// Per-appearance geometry that replaces the default looks.
  final Map<ChartKitAppearance, ChartKitLook> looks;

  /// What a pie, radar, scatter or candle chart uses when it is given no
  /// style of its own; null leaves the chart's defaults.
  final ChartKitPieStyle? pieStyle;
  final ChartKitRadarStyle? radarStyle;
  final ChartKitScatterStyle? scatterStyle;
  final ChartKitCandleStyle? candleStyle;

  ChartKitLook look(ChartKitAppearance a) =>
      looks[a] ?? ChartKitLook.defaultsFor(a);

  static ChartKitTheme of(BuildContext context) =>
      Theme.of(context).extension<ChartKitTheme>() ?? defaults;

  @override
  ChartKitTheme copyWith({
    double? strokeWidth,
    double? gridWidth,
    List<double>? gridDash,
    double? tooltipRadius,
    double? tooltipBorderWidth,
    EdgeInsets? tooltipPadding,
    double? tooltipMargin,
    double? axisLabelGap,
    Map<ChartKitAppearance, ChartKitLook>? looks,
    ChartKitPieStyle? pieStyle,
    ChartKitRadarStyle? radarStyle,
    ChartKitScatterStyle? scatterStyle,
    ChartKitCandleStyle? candleStyle,
  }) => ChartKitTheme(
    strokeWidth: strokeWidth ?? this.strokeWidth,
    gridWidth: gridWidth ?? this.gridWidth,
    gridDash: gridDash ?? this.gridDash,
    tooltipRadius: tooltipRadius ?? this.tooltipRadius,
    tooltipBorderWidth: tooltipBorderWidth ?? this.tooltipBorderWidth,
    tooltipPadding: tooltipPadding ?? this.tooltipPadding,
    tooltipMargin: tooltipMargin ?? this.tooltipMargin,
    axisLabelGap: axisLabelGap ?? this.axisLabelGap,
    looks: looks ?? this.looks,
    pieStyle: pieStyle ?? this.pieStyle,
    radarStyle: radarStyle ?? this.radarStyle,
    scatterStyle: scatterStyle ?? this.scatterStyle,
    candleStyle: candleStyle ?? this.candleStyle,
  );

  @override
  ChartKitTheme lerp(ChartKitTheme? other, double t) => other == null
      ? this
      : ChartKitTheme(
          strokeWidth: lerpDouble(strokeWidth, other.strokeWidth, t)!,
          gridWidth: lerpDouble(gridWidth, other.gridWidth, t)!,
          gridDash: t < .5 ? gridDash : other.gridDash,
          tooltipRadius: lerpDouble(tooltipRadius, other.tooltipRadius, t)!,
          tooltipBorderWidth: lerpDouble(
            tooltipBorderWidth,
            other.tooltipBorderWidth,
            t,
          )!,
          tooltipPadding: EdgeInsets.lerp(
            tooltipPadding,
            other.tooltipPadding,
            t,
          )!,
          tooltipMargin: lerpDouble(tooltipMargin, other.tooltipMargin, t)!,
          axisLabelGap: lerpDouble(axisLabelGap, other.axisLabelGap, t)!,
          looks: t < .5 ? looks : other.looks,
          pieStyle: t < .5 ? pieStyle : other.pieStyle,
          radarStyle: t < .5 ? radarStyle : other.radarStyle,
          scatterStyle: t < .5 ? scatterStyle : other.scatterStyle,
          candleStyle: t < .5 ? candleStyle : other.candleStyle,
        );
}
