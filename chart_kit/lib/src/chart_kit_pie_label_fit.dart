import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'chart_kit_pie_style.dart';

/// How the outside labels were fitted to the box: the wrap [width] they are
/// measured at, their [sizes] (by section index), the pie's [outer] radius,
/// the [spacing] between neighbours and the sections whose label had to move
/// to the other [flipped] side.
final class ChartKitPieLabelFit {
  const ChartKitPieLabelFit({
    required this.width,
    required this.sizes,
    required this.outer,
    required this.spacing,
    this.flipped = const {},
  });

  final double width;
  final Map<int, Size> sizes;
  final double outer;
  final double spacing;
  final Set<int> flipped;
}

/// Which side [mid] (a screen angle) reads from; true is the right side.
bool chartKitPieOnRight(double mid, Set<int> flipped, int index) =>
    (math.cos(mid) >= 0) != flipped.contains(index);

double _stack(Iterable<double> heights, double spacing) {
  var total = 0.0;
  var n = 0;
  for (final h in heights) {
    total += h;
    n++;
  }
  return n == 0 ? 0 : total + (n - 1) * spacing;
}

/// Fits the outside labels of [slots] (section index, mid angle, text) into
/// [size], never shortening a text. Tried in this order, the first that
/// leaves every side's stack within the height wins: the labels' natural wrap
/// with the pie at full size; wider labels (fewer lines) with the pie shrunk
/// to make the width; then the least spacing; then the labels nearest the
/// poles moved to the side that has room. With no fit the last try stands.
ChartKitPieLabelFit? chartKitPieFitLabels({
  required Size size,
  required ChartKitPieStyle style,
  required List<(int, double, String)> slots,
  required Size Function(String text, double maxWidth) measure,
}) {
  if (slots.isEmpty) return null;
  final base = size.width * style.labelMaxWidthFraction;
  final floorRadius = math.min(size.width, size.height) / 2 * .2;

  ChartKitPieLabelFit at(double width, double spacing) {
    final sizes = {for (final s in slots) s.$1: measure(s.$3, width)};
    final widest = sizes.values.map((s) => s.width).reduce(math.max);
    final reserve = widest + style.leaderLength + style.labelGap;
    return ChartKitPieLabelFit(
      width: width,
      sizes: sizes,
      outer: math.max(
        0.0,
        math.min(size.width / 2 - reserve, size.height / 2) -
            style.selectedGrow,
      ),
      spacing: spacing,
    );
  }

  bool fits(ChartKitPieLabelFit f) => [true, false].every(
    (right) =>
        _stack([
          for (final s in slots)
            if (chartKitPieOnRight(s.$2, f.flipped, s.$1) == right)
              f.sizes[s.$1]!.height,
        ], f.spacing) <=
        size.height,
  );

  // Phase 1: wider labels, smaller pie.
  var best = at(base, style.labelSpacing);
  if (fits(best)) return best;
  var width = base;
  while (true) {
    width *= 1.15;
    if (width > size.width * .6) break;
    final next = at(width, style.labelSpacing);
    if (next.outer < floorRadius) break;
    final same =
        next.outer == best.outer &&
        _stack(next.sizes.values.map((s) => s.height), 0) ==
            _stack(best.sizes.values.map((s) => s.height), 0);
    if (same) break; // nothing wraps any more
    best = next;
    if (fits(best)) return best;
  }
  // Phase 2: the least spacing.
  best = at(best.width, 0);
  if (fits(best)) return best;
  // Phase 3: move the labels nearest a pole to the side that has room.
  final flipped = <int>{};
  while (true) {
    final trial = ChartKitPieLabelFit(
      width: best.width,
      sizes: best.sizes,
      outer: best.outer,
      spacing: 0,
      flipped: flipped,
    );
    if (fits(trial)) return trial;
    double total(bool right) => _stack([
      for (final s in slots)
        if (chartKitPieOnRight(s.$2, flipped, s.$1) == right)
          best.sizes[s.$1]!.height,
    ], 0);
    final from = total(true) > total(false);
    final room = size.height - total(!from);
    final movable = [
      for (final s in slots)
        if (chartKitPieOnRight(s.$2, flipped, s.$1) == from &&
            best.sizes[s.$1]!.height <= room)
          s,
    ]..sort((a, b) => math.cos(a.$2).abs().compareTo(math.cos(b.$2).abs()));
    if (movable.isEmpty) return trial;
    flipped.add(movable.first.$1);
  }
}
