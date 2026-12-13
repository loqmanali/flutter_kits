import 'dart:typed_data';
import 'dart:ui';

/// A dot at every [offsets] entry: [radius], ringed by [ringWidth] of
/// [ring] outside it, or [hollow] (a [border]-wide edge in [color] round a
/// [ring]-or-[color] fill). Opaque dots are drawn as a few round-capped
/// point passes instead of three circles each; a translucent colour, or a
/// border thicker than the dot allows, keeps the per-dot circles, where
/// layering would show through.
void chartKitDots(
  Canvas canvas,
  List<Offset> offsets, {
  required double radius,
  required Color color,
  required Color? ring,
  required double ringWidth,
  required bool hollow,
  required double border,
}) {
  if (radius <= 0 || offsets.isEmpty) return;
  final opaque = color.a == 1 && (ring == null || ring.a == 1);
  if (!opaque || (hollow && radius - border / 2 <= 0)) {
    _circles(canvas, offsets, radius, color, ring, ringWidth, hollow, border);
    return;
  }
  final raw = Float32List(offsets.length * 2);
  for (var i = 0; i < offsets.length; i++) {
    raw[2 * i] = offsets[i].dx;
    raw[2 * i + 1] = offsets[i].dy;
  }
  void pass(double r, Color c) {
    if (r <= 0) return;
    canvas.drawRawPoints(
      PointMode.points,
      raw,
      Paint()
        ..color = c
        ..strokeWidth = r * 2
        ..strokeCap = StrokeCap.round,
    );
  }

  if (ring != null && ringWidth > 0) pass(radius + ringWidth, ring);
  pass(radius, color);
  if (hollow) pass(radius - border, ring ?? color);
}

void _circles(
  Canvas canvas,
  List<Offset> offsets,
  double radius,
  Color color,
  Color? ring,
  double ringWidth,
  bool hollow,
  double border,
) {
  for (final o in offsets) {
    if (ring != null && ringWidth > 0) {
      canvas.drawCircle(
        o,
        radius + ringWidth / 2,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
    }
    if (hollow) {
      // Surface fill, then the series' own ring just inside the radius.
      canvas.drawCircle(o, radius, Paint()..color = ring ?? color);
      canvas.drawCircle(
        o,
        radius - border / 2,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = border,
      );
    } else {
      canvas.drawCircle(o, radius, Paint()..color = color);
    }
  }
}
