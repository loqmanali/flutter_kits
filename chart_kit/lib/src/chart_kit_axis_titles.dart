import 'package:flutter/widgets.dart';

/// One axis title: the caller's [child] with the [extent] it needs across
/// the axis, or [text] in [style], which the kit measures as painted
/// (wrapping, at the ambient text scale) and reserves exactly, so it is never
/// cut. A text title on a vertical axis is turned to read bottom to top.
@immutable
final class ChartKitAxisTitle {
  const ChartKitAxisTitle({this.text, this.style, this.child, this.extent = 0})
    : assert(text != null || child != null);

  final String? text;
  final TextStyle? style;
  final Widget? child;

  /// Room a [child] needs, across the axis (height of a horizontal title,
  /// width of a vertical one). Ignored for [text].
  final double extent;

  /// The room reserved for this title, given the [along] length it can use.
  double thickness(BuildContext context, double along, TextDirection dir) {
    if (child != null || text == null) return child == null ? 0 : extent;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textAlign: TextAlign.center,
      textDirection: dir,
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: along);
    final h = painter.height.ceilToDouble();
    painter.dispose();
    return h;
  }
}

/// The titles around a plot. `yStart` and `yEnd` are logical (the physical
/// left under a left-to-right ambient direction, the right under
/// right-to-left); `x` is under the bottom labels, `top` above the plot.
@immutable
final class ChartKitAxisTitles {
  const ChartKitAxisTitles({this.yStart, this.yEnd, this.x, this.top});

  final ChartKitAxisTitle? yStart;
  final ChartKitAxisTitle? yEnd;
  final ChartKitAxisTitle? x;
  final ChartKitAxisTitle? top;

  /// The length a vertical title runs along: the plot's height, but never
  /// less than half the box, so a long horizontal title cannot squeeze it
  /// into wrapping a letter to a line.
  static double verticalSpan(
    Size size,
    double top,
    double bottom,
    double xLabelHeight,
  ) => (size.height - top - bottom - xLabelHeight).clamp(
    size.height / 2,
    double.infinity,
  );

  ChartKitAxisTitle? left(TextDirection d) =>
      d == TextDirection.ltr ? yStart : yEnd;
  ChartKitAxisTitle? right(TextDirection d) =>
      d == TextDirection.ltr ? yEnd : yStart;

  /// The physical room the titles take in a box of [size].
  EdgeInsets insets(
    BuildContext context,
    Size size,
    TextDirection dir,
    double xLabelHeight,
  ) {
    final bottom = x?.thickness(context, size.width, dir) ?? 0;
    final upper = top?.thickness(context, size.width, dir) ?? 0;
    final along = verticalSpan(size, upper, bottom, xLabelHeight);
    return EdgeInsets.fromLTRB(
      left(dir)?.thickness(context, along, dir) ?? 0,
      upper,
      right(dir)?.thickness(context, along, dir) ?? 0,
      bottom,
    );
  }
}
