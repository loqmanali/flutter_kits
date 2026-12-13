import 'package:material_ui/material_ui.dart';

import 'menu_position_calculator.dart';

/// Internal: places [child] at [anchor] (overlay coordinates) within the part
/// of the overlay the keyboard leaves visible.
///
/// The menu extends from the anchor toward the end edge, so it mirrors in
/// right-to-left, and is clamped inside the screen during layout.
class AnchoredMenu extends StatelessWidget {
  const AnchoredMenu({
    super.key,
    required this.anchor,
    required this.textDirection,
    required this.child,
  });

  final Offset anchor;

  /// The direction of the widget that opened the menu; the overlay may have
  /// another one.
  final TextDirection textDirection;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: textDirection,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: CustomSingleChildLayout(
          delegate: _AnchorDelegate(anchor, textDirection),
          child: child,
        ),
      ),
    );
  }
}

class _AnchorDelegate extends SingleChildLayoutDelegate {
  const _AnchorDelegate(this.anchor, this.textDirection);

  final Offset anchor;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(
        const EdgeInsets.all(MenuPositionCalculator.defaultEdgePadding),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = textDirection == TextDirection.rtl
        ? anchor.dx - childSize.width
        : anchor.dx;
    return MenuPositionCalculator.calculateAdjustedPosition(
      Offset(x, anchor.dy),
      childSize,
      size,
    );
  }

  @override
  bool shouldRelayout(_AnchorDelegate oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.textDirection != textDirection;
}
