import 'dart:math' as math;
import 'dart:ui';

import 'chart_kit_line_shape.dart';

/// [offsets] cut into runs of consecutive finite points; a NaN or infinite
/// offset ends a run and is dropped. With no gap the very same list comes
/// back, uncopied.
List<List<Offset>> chartKitRuns(List<Offset> offsets) {
  var clean = true;
  for (final o in offsets) {
    if (!o.dx.isFinite || !o.dy.isFinite) {
      clean = false;
      break;
    }
  }
  if (clean) return offsets.isEmpty ? const [] : [offsets];
  final runs = <List<Offset>>[];
  var run = <Offset>[];
  for (final o in offsets) {
    if (o.dx.isFinite && o.dy.isFinite) {
      run.add(o);
    } else if (run.isNotEmpty) {
      runs.add(run);
      run = <Offset>[];
    }
  }
  if (run.isNotEmpty) runs.add(run);
  return runs;
}

/// The vertices of one run [points] (x increasing) drawn in [shape], as a
/// dense polyline: a curve is sampled about every [step] px, so dashes
/// follow it and the fill closes along it. Every input point is a vertex,
/// exactly. Straight returns [points] itself.
List<Offset> chartKitShaped(
  ChartKitLineShape shape,
  List<Offset> points, {
  double step = 3,
}) {
  if (points.length < 2 || shape == ChartKitLineShape.straight) return points;
  return switch (shape) {
    ChartKitLineShape.straight => points,
    ChartKitLineShape.monotoneCurve => _monotone(points, step),
    _ => _stepped(shape, points),
  };
}

List<Offset> _stepped(ChartKitLineShape shape, List<Offset> p) {
  final out = <Offset>[p.first];
  for (var i = 1; i < p.length; i++) {
    final a = p[i - 1], b = p[i];
    switch (shape) {
      case ChartKitLineShape.stepBefore:
        out.add(Offset(a.dx, b.dy));
      case ChartKitLineShape.stepAfter:
        out.add(Offset(b.dx, a.dy));
      default:
        final m = (a.dx + b.dx) / 2;
        out
          ..add(Offset(m, a.dy))
          ..add(Offset(m, b.dy));
    }
    out.add(b);
  }
  return out;
}

double _sign(double v) => v < 0 ? -1 : 1;

/// Monotone cubic (Steffen 1990). The tangent formulas are ported from
/// d3-shape's `monotone.js`, Copyright Mike Bostock, ISC licence (see
/// `THIRD_PARTY_NOTICES.md`). The tangent at an interior
/// point is zero at a local extremum and never steeper than twice either
/// neighbouring slope, so no segment leaves the range of its two ends.
List<Offset> _monotone(List<Offset> p, double step) {
  final n = p.length;
  final h = [for (var i = 0; i < n - 1; i++) p[i + 1].dx - p[i].dx];
  if (h.any((d) => !(d > 0))) return p; // not strictly increasing in x
  final s = [for (var i = 0; i < n - 1; i++) (p[i + 1].dy - p[i].dy) / h[i]];
  final t = List<double>.filled(n, 0);
  for (var i = 1; i < n - 1; i++) {
    final q = (s[i - 1] * h[i] + s[i] * h[i - 1]) / (h[i - 1] + h[i]);
    t[i] =
        (_sign(s[i - 1]) + _sign(s[i])) *
        math.min(math.min(s[i - 1].abs(), s[i].abs()), 0.5 * q.abs());
  }
  if (n == 2) {
    t[0] = s[0];
    t[1] = s[0];
  } else {
    t[0] = (3 * s[0] - t[1]) / 2;
    t[n - 1] = (3 * s[n - 2] - t[n - 2]) / 2;
  }
  final out = <Offset>[p.first];
  for (var i = 0; i < n - 1; i++) {
    final a = p[i], b = p[i + 1];
    final span = h[i] + (b.dy - a.dy).abs();
    final parts = math.min(64, math.max(1, (span / step).ceil()));
    final lo = math.min(a.dy, b.dy), hi = math.max(a.dy, b.dy);
    for (var k = 1; k < parts; k++) {
      final u = k / parts, u2 = u * u, u3 = u2 * u;
      final h00 = 2 * u3 - 3 * u2 + 1, h10 = u3 - 2 * u2 + u;
      final h01 = -2 * u3 + 3 * u2, h11 = u3 - u2;
      final y =
          h00 * a.dy + h10 * h[i] * t[i] + h01 * b.dy + h11 * h[i] * t[i + 1];
      out.add(Offset(a.dx + u * h[i], y.clamp(lo, hi)));
    }
    out.add(b);
  }
  return out;
}

/// The part of the polyline [pl] (x increasing) between [lo] and [hi],
/// the ends interpolated.
List<Offset> chartKitClipX(List<Offset> pl, double lo, double hi) {
  final out = <Offset>[];
  Offset at(Offset a, Offset b, double x) => b.dx == a.dx
      ? a
      : Offset(x, a.dy + (b.dy - a.dy) * (x - a.dx) / (b.dx - a.dx));
  for (var i = 0; i < pl.length; i++) {
    final p = pl[i];
    if (p.dx >= lo && p.dx <= hi) {
      if (out.isEmpty && i > 0 && p.dx > lo) out.add(at(pl[i - 1], p, lo));
      out.add(p);
      if (i + 1 < pl.length && pl[i + 1].dx > hi && p.dx < hi) {
        out.add(at(p, pl[i + 1], hi));
      }
    } else if (out.isEmpty &&
        p.dx < lo &&
        i + 1 < pl.length &&
        pl[i + 1].dx > hi) {
      out
        ..add(at(p, pl[i + 1], lo))
        ..add(at(p, pl[i + 1], hi));
    }
  }
  return out;
}
