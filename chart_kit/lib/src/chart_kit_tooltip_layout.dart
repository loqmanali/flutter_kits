import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';

/// Stands a tooltip clear of the marks it speaks of and fully inside the
/// chart box.
///
/// With no [marks] it stands centred above [anchor], [margin] clear of it.
/// With [marks] (every mark of the selected stop, each [markRadius] wide) it
/// takes the first of these that touches none of them and fits the box: the
/// free band between the marks ([band] only), above the highest, below the
/// lowest, beside the stop. A card never covers a selected point or its
/// partner series' point.
final class ChartKitTooltipLayout extends SingleChildLayoutDelegate {
  const ChartKitTooltipLayout({
    required this.anchor,
    required this.margin,
    this.marks = const [],
    this.markRadius = 0,
    this.band = false,
  });

  final Offset anchor;
  final double margin;
  final List<Offset> marks;
  final double markRadius;
  final bool band;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = math.max(0.0, size.width - childSize.width);
    final maxTop = math.max(0.0, size.height - childSize.height);
    double cx(double x) => x.clamp(0.0, maxLeft);
    double cy(double y) => y.clamp(0.0, maxTop);
    final centred = cx(anchor.dx - childSize.width / 2);
    final fallback = Offset(centred, cy(anchor.dy - margin - childSize.height));
    if (marks.isEmpty) return fallback;

    final top = marks.map((m) => m.dy).reduce(math.min);
    final bottom = marks.map((m) => m.dy).reduce(math.max);
    final middle = (top + bottom) / 2;
    final keepOut = [
      for (final m in marks) Rect.fromCircle(center: m, radius: markRadius),
    ];
    final box = Offset.zero & size;
    bool fits(Offset at) {
      final rect = at & childSize;
      return rect.right <= box.right + .001 &&
          rect.bottom <= box.bottom + .001 &&
          rect.left >= -.001 &&
          rect.top >= -.001 &&
          keepOut.every((k) => !k.overlaps(rect));
    }

    final reach = markRadius + margin;
    final candidates = [
      if (band && marks.length > 1)
        Offset(centred, middle - childSize.height / 2),
      Offset(centred, top - reach - childSize.height),
      Offset(centred, bottom + reach),
      Offset(anchor.dx + reach, cy(middle - childSize.height / 2)),
      Offset(
        anchor.dx - reach - childSize.width,
        cy(middle - childSize.height / 2),
      ),
    ];
    for (final c in candidates) {
      if (fits(c)) return c;
    }
    return fallback;
  }

  @override
  bool shouldRelayout(ChartKitTooltipLayout old) =>
      old.anchor != anchor ||
      old.margin != margin ||
      old.markRadius != markRadius ||
      old.band != band ||
      !listEquals(old.marks, marks);
}
