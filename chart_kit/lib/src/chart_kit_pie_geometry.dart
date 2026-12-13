import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'chart_kit_pie_label_fit.dart';
import 'chart_kit_pie_labels.dart';
import 'chart_kit_pie_section.dart';
import 'chart_kit_pie_style.dart';

const double _tau = math.pi * 2;

/// A drawn section: its place in the caller's list, where it starts (screen
/// angle, radians) and its nominal sweep, which is exactly `value / total`
/// of a turn; the [ChartKitPieStyle.gap] is taken off geometrically, not here.
@immutable
final class ChartKitPieArc {
  const ChartKitPieArc({
    required this.index,
    required this.section,
    required this.start,
    required this.sweep,
    required this.direction,
  });

  final int index;
  final ChartKitPieSection section;
  final double start;
  final double sweep;

  /// +1 clockwise, -1 counter-clockwise.
  final double direction;

  double get end => start + direction * sweep;
  double get mid => start + direction * sweep / 2;
}

/// Everything a pie draws and answers, worked out once for one size and set
/// of inputs: the arcs, the radii, one [Path] per section and the labels.
/// Construction is cheap and everything is computed on first use; two
/// geometries with equal inputs are `==`, so a painter repaints only when the
/// data, size or style changed, never because a selection moved.
final class ChartKitPieGeometry {
  ChartKitPieGeometry({
    required this.size,
    required this.sections,
    required this.holeRadiusFraction,
    required this.startAngle,
    required this.clockwise,
    required this.style,
    required this.placement,
    required this.labelStyle,
    required this.inkA,
    required this.inkB,
    this.textDirection = TextDirection.ltr,
    this.textScaler = TextScaler.noScaling,
  });

  final Size size;
  final List<ChartKitPieSection> sections;

  /// Hole radius over outer radius: 0 is a pie, in between a donut.
  final double holeRadiusFraction;
  final double startAngle;
  final bool clockwise;
  final ChartKitPieStyle style;
  final ChartKitPieLabelPlacement placement;
  final TextStyle labelStyle;

  /// The two inks an inside label may take; the one that contrasts more with
  /// its section is used.
  final Color inkA;
  final Color inkB;
  final TextDirection textDirection;
  final TextScaler textScaler;

  Offset get center => size.center(Offset.zero);

  late final List<ChartKitPieArc> arcs = _arcs();
  bool get isFullRing => arcs.length == 1;
  double get rounding => isFullRing ? 0 : style.cornerRadius;

  List<ChartKitPieArc> _arcs() {
    var total = 0.0;
    final valid = <int>[];
    for (var i = 0; i < sections.length; i++) {
      final v = sections[i].value;
      assert(() {
        if (v < 0) {
          throw ArgumentError.value(v, 'sections[$i].value', 'is negative');
        }
        return true;
      }());
      if (v > 0 && v.isFinite) {
        valid.add(i);
        total += v;
      }
    }
    final dir = clockwise ? 1.0 : -1.0;
    var at = startAngle;
    return [
      for (final i in valid)
        () {
          final sweep = sections[i].value / total * _tau;
          final arc = ChartKitPieArc(
            index: i,
            section: sections[i],
            start: at,
            sweep: sweep,
            direction: dir,
          );
          at += dir * sweep;
          return arc;
        }(),
    ];
  }

  late final ChartKitPieLabelFit? _fit =
      placement == ChartKitPieLabelPlacement.outside
      ? chartKitPieFitLabels(
          size: size,
          style: style,
          slots: [
            for (final a in arcs)
              if ((a.section.label ?? '').isNotEmpty)
                (a.index, a.mid, a.section.label!),
          ],
          measure: (text, width) => chartKitPieMeasure(
            text,
            labelStyle,
            width,
            textDirection,
            textScaler,
          ),
        )
      : null;

  /// Outer radius of an unselected section; leaves room for the labels (wider
  /// ones, and so a smaller pie, when the stack would not fit the height) and
  /// for the selected section to grow.
  late final double outerRadius =
      _fit?.outer ??
      math.max(0.0, math.min(size.width, size.height) / 2 - style.selectedGrow);

  late final double innerRadius =
      outerRadius * holeRadiusFraction.clamp(0, .95);

  /// One path per arc (same order), built once; corner rounding is a stroke
  /// of [rounding] * 2 over this inset outline.
  late final List<Path> paths = [for (final a in arcs) pathOf(a)];

  /// The outline of [a] with its outer radius grown by [grow], inset by
  /// [rounding] on every side (the painter strokes it back out).
  Path pathOf(ChartKitPieArc a, {double grow = 0}) {
    final r = rounding;
    final c = center;
    final path = Path();
    final outer = outerRadius + grow - r;
    if (outer <= 0) return path;
    if (isFullRing) {
      path.fillType = PathFillType.evenOdd;
      path.addOval(Rect.fromCircle(center: c, radius: outer));
      if (innerRadius > 0) {
        path.addOval(Rect.fromCircle(center: c, radius: innerRadius));
      }
      return path;
    }
    final d = style.gap / 2 + r;
    final hole = innerRadius > 0 ? innerRadius + r : 0.0;
    final s = a.direction;
    final sinHalf = math.sin(a.sweep / 2);
    if (outer <= d) return path;
    final ao = math.asin(d / outer);
    final span = a.sweep - 2 * ao;
    if (span <= 0) return path;
    path.arcTo(
      Rect.fromCircle(center: c, radius: outer),
      a.start + s * ao,
      s * span,
      true,
    );
    if (hole > 0 && sinHalf > 0 && hole > d / sinHalf) {
      final ai = math.asin(d / hole);
      path.arcTo(
        Rect.fromCircle(center: c, radius: hole),
        a.end - s * ai,
        -s * (a.sweep - 2 * ai),
        false,
      );
    } else {
      final dist = sinHalf > 0 ? d / sinHalf : 0.0;
      path.lineTo(c.dx + math.cos(a.mid) * dist, c.dy + math.sin(a.mid) * dist);
    }
    return path..close();
  }

  /// The section index under [p] (the caller's index), or null in the hole,
  /// outside the pie or with nothing to draw. The gaps belong to the nearer
  /// section by angle; [selected] is hit out to its grown radius.
  int? hitTest(Offset p, {int? selected}) {
    if (arcs.isEmpty) return null;
    final v = p - center;
    final r = v.distance;
    if (r < innerRadius) return null;
    final dir = arcs.first.direction;
    final t = ((math.atan2(v.dy, v.dx) - startAngle) * dir) % _tau;
    var cum = 0.0;
    for (final a in arcs) {
      cum += a.sweep;
      if (t < cum || identical(a, arcs.last)) {
        final reach =
            outerRadius + (a.index == selected ? style.selectedGrow : 0);
        return r <= reach ? a.index : null;
      }
    }
    return null;
  }

  ChartKitPieArc? arcOf(int index) {
    for (final a in arcs) {
      if (a.index == index) return a;
    }
    return null;
  }

  /// Labels to paint, by the geometry's placement. Empty for [none].
  late final List<ChartKitPieLabel> labels = switch (placement) {
    ChartKitPieLabelPlacement.none => const [],
    ChartKitPieLabelPlacement.outside => chartKitPieOutsideLabels(
      slots: [
        for (final a in arcs)
          if (_fit?.sizes[a.index] case final s?)
            (a.index, a.mid, s, a.section.label!),
      ],
      center: center,
      outer: outerRadius,
      leader: style.leaderLength,
      gap: style.labelGap,
      spacing: _fit?.spacing ?? style.labelSpacing,
      height: size.height,
      layoutWidth: _fit?.width ?? 0,
      flipped: _fit?.flipped ?? const {},
    ),
    ChartKitPieLabelPlacement.inside => _insideLabels(),
  };

  List<ChartKitPieLabel> _insideLabels() {
    final out = <ChartKitPieLabel>[];
    final pad = style.insideLabelPadding;
    for (final a in arcs) {
      final text = a.section.label;
      if (text == null || text.isEmpty) continue;
      final size = chartKitPieMeasure(
        text,
        labelStyle,
        double.infinity,
        textDirection,
        textScaler,
      );
      final radius = innerRadius > 0
          ? (innerRadius + outerRadius) / 2
          : outerRadius * .6;
      final at = center + Offset(math.cos(a.mid), math.sin(a.mid)) * radius;
      final rect = Rect.fromCenter(
        center: at,
        width: size.width,
        height: size.height,
      );
      final box = rect.inflate(pad);
      final fits = [
        box.topLeft,
        box.topRight,
        box.bottomLeft,
        box.bottomRight,
      ].every((p) => _inWedge(a, p));
      if (!fits) continue;
      out.add(
        ChartKitPieLabel(
          index: a.index,
          text: text,
          rect: rect,
          layoutWidth: size.width + 1,
          textAlign: TextAlign.center,
          color: _inkFor(a.section.color),
        ),
      );
    }
    return out;
  }

  bool _inWedge(ChartKitPieArc a, Offset p) {
    final v = p - center;
    final r = v.distance;
    if (r > outerRadius - style.gap || r < innerRadius + style.gap) {
      return false;
    }
    var off = (math.atan2(v.dy, v.dx) - a.mid) % _tau;
    if (off > math.pi) {
      off -= _tau;
    }
    final edge = a.sweep / 2 - math.asin(math.min(1, style.gap / 2 / r));
    return off.abs() <= edge;
  }

  Color _inkFor(Color bg) =>
      _contrast(bg, inkA) >= _contrast(bg, inkB) ? inkA : inkB;

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance() + .05;
    final lb = b.computeLuminance() + .05;
    return la > lb ? la / lb : lb / la;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChartKitPieGeometry &&
          other.size == size &&
          listEquals(other.sections, sections) &&
          other.holeRadiusFraction == holeRadiusFraction &&
          other.startAngle == startAngle &&
          other.clockwise == clockwise &&
          other.style == style &&
          other.placement == placement &&
          other.labelStyle == labelStyle &&
          other.inkA == inkA &&
          other.inkB == inkB &&
          other.textDirection == textDirection &&
          other.textScaler == textScaler;

  @override
  int get hashCode => Object.hash(
    size,
    Object.hashAll(sections),
    holeRadiusFraction,
    startAngle,
    clockwise,
    style,
    placement,
    labelStyle,
    textDirection,
  );
}
