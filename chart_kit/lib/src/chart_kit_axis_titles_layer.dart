import 'package:flutter/widgets.dart';

import 'chart_kit_axis_titles.dart';
import 'chart_kit_plot_layout.dart';

/// Draws the titles in the room [ChartKitAxisTitles.insets] reserved.
final class ChartKitAxisTitlesLayer extends StatelessWidget {
  const ChartKitAxisTitlesLayer({
    required this.layout,
    required this.titles,
    required this.direction,
    super.key,
  });

  final ChartKitPlotLayout layout;
  final ChartKitAxisTitles titles;

  /// The ambient direction, restored for the titles' text.
  final TextDirection direction;

  @override
  Widget build(BuildContext context) {
    final inset = layout.titleInsets;
    final size = layout.size;
    final along = ChartKitAxisTitles.verticalSpan(
      size,
      inset.top,
      inset.bottom,
      layout.axes.xLabelHeight,
    );
    return Directionality(
      textDirection: direction,
      child: Stack(
        children: [
          if (titles.top != null)
            Positioned(
              left: 0,
              top: 0,
              width: size.width,
              height: inset.top,
              child: _Title(titles.top!, turned: false),
            ),
          if (titles.x != null)
            Positioned(
              left: 0,
              top: size.height - inset.bottom,
              width: size.width,
              height: inset.bottom,
              child: _Title(titles.x!, turned: false),
            ),
          if (titles.left(direction) != null)
            Positioned(
              left: 0,
              top: inset.top,
              width: inset.left,
              height: along,
              child: _Title(titles.left(direction)!, turned: true),
            ),
          if (titles.right(direction) != null)
            Positioned(
              left: size.width - inset.right,
              top: inset.top,
              width: inset.right,
              height: along,
              child: _Title(titles.right(direction)!, turned: true),
            ),
        ],
      ),
    );
  }
}

final class _Title extends StatelessWidget {
  const _Title(this.title, {required this.turned});

  final ChartKitAxisTitle title;
  final bool turned;

  @override
  Widget build(BuildContext context) {
    final child =
        title.child ??
        Text(title.text!, textAlign: TextAlign.center, style: title.style);
    return Center(
      child: turned && title.child == null
          ? RotatedBox(quarterTurns: 3, child: child)
          : child,
    );
  }
}
