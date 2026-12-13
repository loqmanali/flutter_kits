import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'chart_kit_pie_labels.dart' show chartKitPieMeasure;
import 'chart_kit_radar_data_set.dart';
import 'chart_kit_radar_style.dart';

/// A radar axis title ready to paint, laid out at [layoutWidth].
@immutable
final class ChartKitRadarTitle {
  const ChartKitRadarTitle({
    required this.text,
    required this.rect,
    required this.layoutWidth,
  });

  final String text;
  final Rect rect;
  final double layoutWidth;
}

/// Everything a radar draws and answers, worked out once for one size and
/// set of inputs; computed on first use, `==` on equal inputs (see
/// `ChartKitPieGeometry`). Needs at least three axes; with fewer it draws
/// nothing (and asserts in debug).
final class ChartKitRadarGeometry {
  ChartKitRadarGeometry({
    required this.size,
    required this.titles,
    required this.dataSets,
    required this.min,
    required this.max,
    required this.ticks,
    required this.gridShape,
    required this.startAngle,
    required this.clockwise,
    required this.style,
    required this.titleStyle,
    this.textDirection = TextDirection.ltr,
    this.textScaler = TextScaler.noScaling,
  });

  final Size size;
  final List<String> titles;
  final List<ChartKitRadarDataSet> dataSets;
  final double min;
  final double max;
  final int ticks;
  final ChartKitRadarGridShape gridShape;
  final double startAngle;
  final bool clockwise;
  final ChartKitRadarStyle style;
  final TextStyle titleStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;

  Offset get center => size.center(Offset.zero);
  int get axisCount => titles.length;
  bool get isDrawable {
    assert(titles.length >= 3, 'a radar chart needs at least three axes');
    return titles.length >= 3;
  }

  double angleOf(int axis) =>
      startAngle +
      (clockwise ? 1 : -1) * axis * math.pi * 2 / math.max(1, axisCount);

  Rect _rectOf(int axis, Size s, double r) {
    final a = angleOf(axis);
    final anchor =
        center + Offset(math.cos(a), math.sin(a)) * (r + style.titleGap);
    return Rect.fromLTWH(
      anchor.dx - s.width * (1 - math.cos(a)) / 2,
      anchor.dy - s.height * (1 - math.sin(a)) / 2,
      s.width,
      s.height,
    );
  }

  bool _clear(List<Rect> rects) {
    final box = (Offset.zero & size).deflate(1);
    for (var i = 0; i < rects.length; i++) {
      if (!box.contains(rects[i].topLeft) ||
          !box.contains(rects[i].bottomRight)) {
        return false;
      }
      for (var j = 0; j < i; j++) {
        if (rects[i].inflate(.5).overlaps(rects[j])) return false;
      }
    }
    return true;
  }

  /// The widest single word of any title.
  late final double _longestWord = () {
    var word = 0.0;
    for (final t in titles) {
      for (final w in t.split(RegExp(r'\s+'))) {
        if (w.isEmpty) continue;
        word = math.max(
          word,
          chartKitPieMeasure(
            w,
            titleStyle,
            double.infinity,
            textDirection,
            textScaler,
          ).width,
        );
      }
    }
    return word;
  }();

  /// Wrap widths to try: the style's share of the width, narrower down to the
  /// longest single word, then wider (a word wider than the share).
  List<double> get _wrapWidths {
    final base = size.width * style.titleMaxWidthFraction;
    final word = _longestWord + 1;
    final out = [base];
    for (var w = base * .85; w > word; w *= .85) {
      out.add(w);
    }
    if (word < base) out.add(word);
    for (var w = base * 1.15; w < size.width * .5; w *= 1.15) {
      out.add(w);
    }
    return out;
  }

  /// The wrap width and ring radius that keep every title whole, inside the
  /// box and clear of the others: for each wrap width the ring is shrunk from
  /// the largest the box allows until the titles fit, and the width that
  /// leaves the largest ring wins (the widest on a tie). Narrower wraps are
  /// tried when a wider one cannot fit; a title is never cut.
  late final ({double width, double radius, List<Size> sizes}) _fit = () {
    if (!isDrawable) return (width: 0.0, radius: 0.0, sizes: const <Size>[]);
    final top = math.max(0.0, math.min(size.width, size.height) / 2);
    final floor = top * .2;
    ({double width, double radius, List<Size> sizes})? best;
    ({double width, double radius, List<Size> sizes}) last = (
      width: 0.0,
      radius: 0.0,
      sizes: const <Size>[],
    );
    for (final w in _wrapWidths) {
      final sizes = [
        for (final t in titles)
          chartKitPieMeasure(t, titleStyle, w, textDirection, textScaler),
      ];
      last = (width: w, radius: floor, sizes: sizes);
      if (best != null && best.radius >= top - style.titleGap) break;
      for (var r = top - style.titleGap; r >= floor; r -= 1) {
        if (best != null && r <= best.radius) break;
        if (_clear([
          for (var i = 0; i < sizes.length; i++) _rectOf(i, sizes[i], r),
        ])) {
          best = (width: w, radius: r, sizes: sizes);
          break;
        }
      }
    }
    return best ?? last;
  }();

  /// Radius of the outermost ring; leaves room for every title, so each stays
  /// inside the box and apart from the others.
  double get radius => _fit.radius;

  /// Each title sits just past its axis's end, aligned continuously: centred
  /// above and below, flush against the axis at the sides.
  late final List<ChartKitRadarTitle> titleBoxes = [
    for (var i = 0; i < _fit.sizes.length; i++)
      ChartKitRadarTitle(
        text: titles[i],
        layoutWidth: _fit.width,
        rect: _rectOf(i, _fit.sizes[i], radius),
      ),
  ];

  /// Where [value] sits on axis [axis].
  Offset pointAt(int axis, double value) {
    final span = max - min;
    final t = span <= 0 || !value.isFinite
        ? 0.0
        : ((value - min) / span).clamp(0.0, 1.0);
    final a = angleOf(axis);
    return center + Offset(math.cos(a), math.sin(a)) * (radius * t);
  }

  /// Each data set's corners, one per axis.
  late final List<List<Offset>> vertices = [
    if (isDrawable)
      for (final d in dataSets)
        [
          for (var i = 0; i < axisCount; i++)
            pointAt(i, i < d.values.length ? d.values[i] : min),
        ],
  ];

  /// Each data set's filled outline.
  late final List<Path> fills = [
    for (final v in vertices) Path()..addPolygon(v, true),
  ];

  /// The grid rings (polygons or circles), then the axes, as one path each.
  late final Path rings = () {
    final p = Path();
    if (!isDrawable) return p;
    for (var k = 1; k <= ticks; k++) {
      final r = radius * k / ticks;
      if (gridShape == ChartKitRadarGridShape.circle) {
        p.addOval(Rect.fromCircle(center: center, radius: r));
      } else {
        p.addPolygon([
          for (var i = 0; i < axisCount; i++)
            center + Offset(math.cos(angleOf(i)), math.sin(angleOf(i))) * r,
        ], true);
      }
    }
    return p;
  }();

  late final Path spokes = () {
    final p = Path();
    if (!isDrawable) return p;
    for (var i = 0; i < axisCount; i++) {
      p
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angleOf(i)) * radius,
          center.dy + math.sin(angleOf(i)) * radius,
        );
    }
    return p;
  }();

  /// A vertex within [ChartKitRadarStyle.hitRadius] of [p] (the nearest; the
  /// later data set on a tie), else the data set whose polygon holds [p] (the
  /// last drawn, topmost wins), else null.
  ChartKitRadarSelection? hitTest(Offset p) {
    if (!isDrawable) return null;
    ChartKitRadarSelection? best;
    var near = style.hitRadius;
    for (var d = 0; d < vertices.length; d++) {
      for (var i = 0; i < vertices[d].length; i++) {
        final dist = (vertices[d][i] - p).distance;
        if (dist <= near) {
          near = dist;
          best = ChartKitRadarSelection(d, i);
        }
      }
    }
    if (best != null) return best;
    for (var d = fills.length - 1; d >= 0; d--) {
      if (fills[d].contains(p)) return ChartKitRadarSelection(d);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChartKitRadarGeometry &&
          other.size == size &&
          listEquals(other.titles, titles) &&
          listEquals(other.dataSets, dataSets) &&
          other.min == min &&
          other.max == max &&
          other.ticks == ticks &&
          other.gridShape == gridShape &&
          other.startAngle == startAngle &&
          other.clockwise == clockwise &&
          other.style == style &&
          other.titleStyle == titleStyle &&
          other.textDirection == textDirection &&
          other.textScaler == textScaler;

  @override
  int get hashCode => Object.hash(
    size,
    Object.hashAll(titles),
    Object.hashAll(dataSets),
    min,
    max,
    ticks,
    gridShape,
    startAngle,
    clockwise,
    style,
    titleStyle,
  );
}
