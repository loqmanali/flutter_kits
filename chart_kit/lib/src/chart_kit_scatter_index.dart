import 'dart:math' as math;
import 'dart:typed_data';

/// A uniform grid over points in pixels, built once per layout, answering
/// "which point is nearest, within its own reach" in O(1) on average.
///
/// A point is hit when the query lies within `reach[i]` of it (so a bubble
/// larger than the finger's radius is hit by its own body). The nearest
/// centre wins; a tie goes to the later point, which is drawn on top.
final class ChartKitScatterIndex {
  ChartKitScatterIndex({
    required this.px,
    required this.py,
    required this.reach,
    required this.ids,
    required double cell,
  }) : _cell = _fit(px, py, cell) {
    final n = px.length;
    if (n == 0) {
      _cols = _rows = 1;
      _start = Int32List(2);
      _items = Int32List(0);
      return;
    }
    _minX = px.reduce(math.min);
    _minY = py.reduce(math.min);
    final maxX = px.reduce(math.max);
    final maxY = py.reduce(math.max);
    _cols = ((maxX - _minX) / _cell).floor() + 1;
    _rows = ((maxY - _minY) / _cell).floor() + 1;
    _start = Int32List(_cols * _rows + 1);
    final slot = Int32List(n);
    for (var i = 0; i < n; i++) {
      slot[i] = _rowOf(py[i]) * _cols + _colOf(px[i]);
      _start[slot[i] + 1]++;
    }
    for (var c = 0; c < _cols * _rows; c++) {
      _start[c + 1] += _start[c];
    }
    final fill = Int32List.fromList(_start);
    _items = Int32List(n);
    for (var i = 0; i < n; i++) {
      _items[fill[slot[i]]++] = i;
    }
  }

  /// Pixel centres, hit reach, and the caller's id of each point (ascending
  /// in drawing order).
  final Float64List px;
  final Float64List py;
  final Float64List reach;
  final Int32List ids;

  final double _cell;
  double _minX = 0;
  double _minY = 0;
  late final int _cols;
  late final int _rows;
  late final Int32List _start;
  late final Int32List _items;

  /// The cell grows until the grid holds at most 65 536 cells.
  static double _fit(Float64List px, Float64List py, double cell) {
    var c = math.max(cell, 1e-3);
    if (px.isEmpty) return c;
    final w = px.reduce(math.max) - px.reduce(math.min);
    final h = py.reduce(math.max) - py.reduce(math.min);
    while ((w / c + 1) * (h / c + 1) > 65536) {
      c *= 1.5;
    }
    return c;
  }

  int _colOf(double x) => ((x - _minX) / _cell).floor().clamp(0, _cols - 1);
  int _rowOf(double y) => ((y - _minY) / _cell).floor().clamp(0, _rows - 1);

  /// The id of the point hit at ([x], [y]), or null. `cell` must be at least
  /// the largest `reach` for this to see every candidate.
  int? nearest(double x, double y) {
    if (px.isEmpty) return null;
    final c = _colOf(x);
    final r = _rowOf(y);
    var best = -1;
    var bestD = double.infinity;
    for (var rr = math.max(0, r - 1); rr <= math.min(_rows - 1, r + 1); rr++) {
      for (
        var cc = math.max(0, c - 1);
        cc <= math.min(_cols - 1, c + 1);
        cc++
      ) {
        final cellIndex = rr * _cols + cc;
        for (var k = _start[cellIndex]; k < _start[cellIndex + 1]; k++) {
          final i = _items[k];
          final dx = px[i] - x;
          final dy = py[i] - y;
          final d = dx * dx + dy * dy;
          if (d > reach[i] * reach[i]) continue;
          if (d < bestD || (d == bestD && ids[i] > ids[best])) {
            best = i;
            bestD = d;
          }
        }
      }
    }
    return best < 0 ? null : ids[best];
  }

  /// The same answer by scanning every point: the reference for [nearest].
  int? nearestBrute(double x, double y) {
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < px.length; i++) {
      final dx = px[i] - x;
      final dy = py[i] - y;
      final d = dx * dx + dy * dy;
      if (d > reach[i] * reach[i]) continue;
      if (d < bestD || (d == bestD && ids[i] > ids[best])) {
        best = i;
        bestD = d;
      }
    }
    return best < 0 ? null : ids[best];
  }
}
