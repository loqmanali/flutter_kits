import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// How a tooltip box looks. Null fields fall back to the ambient
/// `ColorScheme` (`surfaceContainerHigh`, `outlineVariant`) and [ChartKitTheme].
@immutable
final class ChartKitTooltipStyle {
  const ChartKitTooltipStyle({
    this.color,
    this.borderColor,
    this.padding,
    this.margin,
    this.radius,
    this.borderWidth,
  });
  final Color? color;
  final Color? borderColor;
  final EdgeInsets? padding;

  /// Gap between the tooltip and the mark it speaks of.
  final double? margin;

  /// Corner radius and border width; null keeps [ChartKitTheme]'s.
  final double? radius;
  final double? borderWidth;
}
