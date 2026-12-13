import 'dart:math' as math;
import 'dart:ui';

/// A texture strip on the original page, projected around a cylindrical fold.
class CurlStrip {
  const CurlStrip(this.source, this.projected, this.back, this.shade);
  final List<Offset> source;
  final List<Offset> projected;
  final bool back;
  final double shade;
}

/// Geometry only: independent of frame rate, pixels, fonts and application state.
List<CurlStrip> curlStrips(Size size, Offset corner, Offset target) {
  final delta = corner - target;
  final distance = delta.distance;
  if (distance < 1) return const [];
  final radius = math.min(size.width * .04, distance * .12);
  final normal = delta / distance;
  final tangent = Offset(-normal.dy, normal.dx);
  final middle = (corner + target) / 2 - normal * (math.pi * radius / 2);
  double dot(Offset p, Offset axis) => p.dx * axis.dx + p.dy * axis.dy;
  final bounds = [
    Offset.zero,
    Offset(size.width, 0),
    size.bottomRight(Offset.zero),
    Offset(0, size.height)
  ];
  final local = bounds
      .map((p) => Offset(dot(p - middle, normal), dot(p - middle, tangent)))
      .toList();
  final low = local.map((p) => p.dx).reduce(math.min);
  final high = local.map((p) => p.dx).reduce(math.max);
  final cuts = <double>{
    low,
    high,
    if (low < 0 && high > 0) 0,
    for (var i = 1; i <= 48; i++)
      if (math.pi * radius * i / 48 > low && math.pi * radius * i / 48 < high)
        math.pi * radius * i / 48,
  }.toList()
    ..sort();
  Offset project(Offset p) {
    final d = dot(p - middle, normal);
    if (d <= 0) return p;
    final q = d < math.pi * radius
        ? radius * math.sin(d / radius)
        : -(d - math.pi * radius);
    return p + normal * (q - d);
  }

  final strips = <CurlStrip>[];
  for (var i = 0; i < cuts.length - 1; i++) {
    var poly = _clip(local, cuts[i], true);
    poly = _clip(poly, cuts[i + 1], false);
    if (poly.length < 3) continue;
    final source =
        poly.map((p) => middle + normal * p.dx + tangent * p.dy).toList();
    final angle = ((cuts[i] + cuts[i + 1]) / 2 / radius).clamp(0.0, math.pi);
    strips.add(CurlStrip(source, source.map(project).toList(),
        angle > math.pi / 2, math.sin(angle) * .20));
  }
  return strips;
}

List<Offset> _clip(List<Offset> poly, double cut, bool greater) {
  final result = <Offset>[];
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i], b = poly[(i + 1) % poly.length];
    final da = (a.dx - cut) * (greater ? 1 : -1);
    final db = (b.dx - cut) * (greater ? 1 : -1);
    if (da >= 0) result.add(a);
    if ((da >= 0) != (db >= 0)) result.add(Offset.lerp(a, b, da / (da - db))!);
  }
  return result;
}
