import 'package:material_ui/material_ui.dart';

import 'chart_kit_theme.dart';
import 'chart_kit_tooltip_style.dart';

/// The box around a tooltip's content; the content is the caller's.
final class ChartKitTooltip extends StatelessWidget {
  const ChartKitTooltip({required this.style, required this.child, super.key});

  final ChartKitTooltipStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final geometry = ChartKitTheme.of(context);
    final width = style.borderWidth ?? geometry.tooltipBorderWidth;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.color ?? scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(
          style.radius ?? geometry.tooltipRadius,
        ),
        border: width == 0
            ? null
            : Border.all(
                color: style.borderColor ?? scheme.outlineVariant,
                width: width,
              ),
      ),
      child: Padding(
        padding: style.padding ?? geometry.tooltipPadding,
        child: child,
      ),
    );
  }
}
