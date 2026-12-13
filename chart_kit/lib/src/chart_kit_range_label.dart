import 'package:material_ui/material_ui.dart';

import 'chart_kit_look.dart';
import 'chart_kit_plot_layout.dart';

/// A value written at one end of the selected capsule, in a small chip of
/// [fill], just outside it: [above] the top end, else below the bottom end.
final class ChartKitRangeLabel extends StatelessWidget {
  const ChartKitRangeLabel({
    required this.layout,
    required this.x,
    required this.y,
    required this.above,
    required this.look,
    required this.fill,
    required this.child,
    super.key,
  });

  final ChartKitPlotLayout layout;
  final double x;
  final double y;
  final bool above;
  final ChartKitLook look;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: layout.xOf(x),
    top: layout.yOf(y) + (above ? -look.capsuleLabelGap : look.capsuleLabelGap),
    child: FractionalTranslation(
      translation: Offset(-.5, above ? -1 : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(look.capsuleLabelRadius),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: look.capsuleLabelPadding),
          child: child,
        ),
      ),
    ),
  );
}
