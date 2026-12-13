import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'curl_geometry.dart';

class CurlPainter extends CustomPainter {
  const CurlPainter(
      {required this.front,
      required this.back,
      required this.under,
      required this.corner,
      required this.target,
      required this.shadow});
  final ui.Image front, back, under;
  final Offset corner, target;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    final strips = curlStrips(size, corner, target);
    if (strips.isEmpty) {
      canvas.drawImageRect(
          front,
          Rect.fromLTWH(0, 0, front.width.toDouble(), front.height.toDouble()),
          rect,
          Paint());
      canvas.restore();
      return;
    }
    canvas.drawImageRect(
        under,
        Rect.fromLTWH(0, 0, under.width.toDouble(), under.height.toDouble()),
        rect,
        Paint());
    for (final isBack in [false, true]) {
      if (isBack) {
        final silhouette = Path();
        for (final strip in strips.where((s) => s.back)) {
          silhouette.addPolygon(strip.projected, true);
        }
        canvas.save();
        canvas.translate(3, 3);
        canvas.drawPath(
            silhouette,
            Paint()
              ..color = shadow.withValues(alpha: .28)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
        canvas.restore();
      }
      final image = isBack ? back : front;
      final positions = <Offset>[], coords = <Offset>[];
      final colors = <Color>[];
      for (final strip in strips.where((s) => s.back == isBack)) {
        for (var i = 1; i < strip.source.length - 1; i++) {
          for (final k in [0, i, i + 1]) {
            positions.add(strip.projected[k]);
            coords.add(Offset(strip.source[k].dx * image.width / size.width,
                strip.source[k].dy * image.height / size.height));
            // Physical light modulation, not a product palette color.
            final level = (255 * (1 - strip.shade)).round();
            colors.add(Color.fromARGB(255, level, level, level));
          }
        }
      }
      if (positions.isEmpty) continue;
      final vertices = ui.Vertices(ui.VertexMode.triangles, positions,
          textureCoordinates: coords, colors: colors);
      final paint = Paint()
        ..isAntiAlias = true
        ..filterQuality = FilterQuality.medium
        ..shader = ui.ImageShader(
            image,
            TileMode.clamp,
            TileMode.clamp,
            Float64List.fromList(
                [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]));
      canvas.drawVertices(vertices, BlendMode.modulate, paint);
      vertices.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CurlPainter old) =>
      old.front != front ||
      old.under != under ||
      old.target != target ||
      old.corner != corner ||
      old.shadow != shadow;
}
