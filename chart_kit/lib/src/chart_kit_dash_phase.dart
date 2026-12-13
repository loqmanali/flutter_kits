import 'dart:math' as math;
import 'dart:typed_data';

import 'chart_kit_line_shape.dart';
import 'chart_kit_point.dart';

final class _Lengths {
  _Lengths(this.sx, this.sy, this.stepped, this.cumulative);
  final double sx;
  final double sy;
  final bool stepped;

  /// Pixel length of the line from the start of the run each point is in.
  final Float64List cumulative;
}

final _cache = Expando<_Lengths>('chartKitDashPhase');

/// How far along its line, in pixels, point [index] of [points] stands from
/// the start of its run (a gap starts a new one), so a dash pattern can
/// begin in a zoomed window at the phase it has in the whole line and not
/// crawl as the window pans. Lengths are taken at the scale of [sx] and [sy]
/// pixels per data unit: straight segments by their chord, a step by its two
/// legs; a curve by its chords, a close estimate of its arc. The table is
/// built once per list and scale (O(n)), then each frame is a lookup.
double chartKitDashPhase(
  List<ChartKitPoint> points,
  int index,
  double sx,
  double sy,
  ChartKitLineShape shape,
) {
  if (index <= 0 || index >= points.length) return 0;
  final stepped =
      shape != ChartKitLineShape.straight &&
      shape != ChartKitLineShape.monotoneCurve;
  var table = _cache[points];
  if (table == null ||
      table.sx != sx ||
      table.sy != sy ||
      table.stepped != stepped) {
    final cum = Float64List(points.length);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      if (!(a.x.isFinite && a.y.isFinite && b.x.isFinite && b.y.isFinite)) {
        continue;
      }
      final dx = (b.x - a.x) * sx, dy = (b.y - a.y) * sy;
      cum[i] =
          cum[i - 1] +
          (stepped ? dx.abs() + dy.abs() : math.sqrt(dx * dx + dy * dy));
    }
    table = _cache[points] = _Lengths(sx, sy, stepped, cum);
  }
  return table.cumulative[index];
}
