import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'chart_kit_pie_label_fit.dart';

/// A label ready to paint: the [rect] it fills (the longest line's width by
/// the text's height), laid out at [layoutWidth] so it wraps as measured.
/// [leader] is the outside label's polyline (empty inside).
final class ChartKitPieLabel {
  const ChartKitPieLabel({
    required this.index,
    required this.text,
    required this.rect,
    required this.layoutWidth,
    required this.textAlign,
    this.leader = const [],
    this.color,
  });

  final int index;
  final String text;
  final Rect rect;
  final double layoutWidth;

  /// Physical alignment: outside labels hug the pie from either side.
  final TextAlign textAlign;
  final List<Offset> leader;

  /// Overrides the ambient label colour (inside labels, for contrast).
  final Color? color;
}

/// Lays [text] out at most [maxWidth] wide (longest-line basis, so the box is
/// tight) and returns its size. The text is never cut.
Size chartKitPieMeasure(
  String text,
  TextStyle style,
  double maxWidth,
  TextDirection direction,
  TextScaler scaler,
) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
    textWidthBasis: TextWidthBasis.longestLine,
  )..layout(maxWidth: maxWidth);
  final size = tp.size;
  tp.dispose();
  return size;
}

/// Places outside labels: each side stacked in angle order, pushed apart by
/// [spacing], then kept inside `0..height`. A section in [flipped] reads
/// from the opposite side. [slots] holds, per label, its
/// section index, mid angle, measured size and text.
List<ChartKitPieLabel> chartKitPieOutsideLabels({
  required List<(int, double, Size, String)> slots,
  required Offset center,
  required double outer,
  required double leader,
  required double gap,
  required double spacing,
  required double height,
  required double layoutWidth,
  Set<int> flipped = const {},
}) {
  final out = <ChartKitPieLabel>[];
  for (final right in [true, false]) {
    final side = [
      for (final s in slots)
        if (chartKitPieOnRight(s.$2, flipped, s.$1) == right) s,
    ]..sort((a, b) => math.sin(a.$2).compareTo(math.sin(b.$2)));
    final tops = [
      for (final s in side)
        center.dy + math.sin(s.$2) * (outer + leader / 2) - s.$3.height / 2,
    ];
    for (var i = 1; i < side.length; i++) {
      tops[i] = math.max(
        tops[i],
        tops[i - 1] + side[i - 1].$3.height + spacing,
      );
    }
    for (var i = side.length - 1; i >= 0; i--) {
      final limit = i == side.length - 1 ? height : tops[i + 1] - spacing;
      tops[i] = math.min(tops[i], limit - side[i].$3.height);
    }
    for (var i = 0; i < side.length; i++) {
      tops[i] = math.max(
        tops[i],
        i == 0 ? 0 : tops[i - 1] + side[i - 1].$3.height + spacing,
      );
    }
    final edge = center.dx + (right ? 1 : -1) * (outer + leader);
    for (var i = 0; i < side.length; i++) {
      final (index, mid, size, text) = side[i];
      final left = right ? edge + gap : edge - gap - size.width;
      final y = tops[i] + size.height / 2;
      out.add(
        ChartKitPieLabel(
          index: index,
          text: text,
          rect: Rect.fromLTWH(left, tops[i], size.width, size.height),
          layoutWidth: layoutWidth,
          textAlign: right ? TextAlign.left : TextAlign.right,
          leader: [
            center + Offset(math.cos(mid), math.sin(mid)) * outer,
            center +
                Offset(math.cos(mid), math.sin(mid)) * (outer + leader / 2),
            Offset(edge, y),
          ],
        ),
      );
    }
  }
  out.sort((a, b) => a.index.compareTo(b.index));
  return out;
}
