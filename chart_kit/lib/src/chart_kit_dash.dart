import 'dart:ui';

/// [points] drawn as a polyline cut into dashes ([dash] is dash then gap, in
/// logical pixels), added to [into] when given. One walk over the segments,
/// the phase carried round every corner, so a dash that spans a corner is
/// one subpath. An empty or non-positive [dash] draws the polyline solid.
/// [phase] starts the pattern that far along it (a polyline that is the
/// tail of a longer line passes the length already behind it).
Path chartKitDashed(
  List<Offset> points,
  List<double> dash, [
  Path? into,
  double phase = 0,
]) {
  final out = into ?? Path();
  if (points.isEmpty) return out;
  if (dash.length < 2 || dash.first <= 0) {
    return out..addPolygon(points, false);
  }
  final on = dash[0];
  final off = dash[1] < 0 ? 0.0 : dash[1];
  final cycle = on + off;
  final at = cycle > 0 && phase.isFinite ? phase % cycle : 0.0;
  var drawing = at < on;
  // length still to go in the current dash or gap
  var left = drawing ? on - at : off - (at - on);
  var open = false; // a dash subpath has been started
  var prev = points.first;
  for (var i = 1; i < points.length; i++) {
    final next = points[i];
    final len = (next - prev).distance;
    if (len == 0) continue;
    var t = 0.0;
    while (t < len) {
      final from = t == 0 ? prev : Offset.lerp(prev, next, t / len)!;
      final rest = len - t;
      final Offset to;
      if (left >= rest) {
        to = next;
        t = len;
        left -= rest;
      } else {
        t += left;
        to = Offset.lerp(prev, next, t / len)!;
        left = 0;
      }
      if (drawing) {
        if (!open) {
          out.moveTo(from.dx, from.dy);
          open = true;
        }
        out.lineTo(to.dx, to.dy);
      }
      if (left <= 0) {
        drawing = !drawing;
        left = drawing ? on : off;
        open = false;
      }
    }
    prev = next;
  }
  return out;
}
