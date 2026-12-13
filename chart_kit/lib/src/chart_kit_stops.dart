import 'chart_kit_line_series.dart';
import 'chart_kit_stop.dart';

/// The stops a finger can select across [series]: with one series its
/// points, with several the distinct x values in order, each carrying the
/// marks standing there (by series, then by point). A gap (a point with no
/// value) is not a stop. O(n) when each series runs in ascending x (a merge),
/// O(n log n) otherwise.
List<ChartKitStop> chartKitStopsOf(List<ChartKitLineSeries> series) {
  ChartKitMark mark(ChartKitLineSeries s, int i) => ChartKitMark(
    s.points[i],
    color: s.dotColor ?? s.color,
    hollow: s.hollow ?? false,
  );
  if (series.length == 1) {
    final s = series.first;
    return [
      for (var i = 0; i < s.points.length; i++)
        if (!s.points[i].isGap) ChartKitStop(s.points[i].x, [mark(s, i)]),
    ];
  }
  if (series.every(_ascending)) return _merged(series, mark);
  final byX = <double, List<ChartKitMark>>{};
  for (final s in series) {
    for (var i = 0; i < s.points.length; i++) {
      if (s.points[i].isGap) continue;
      (byX[s.points[i].x] ??= []).add(mark(s, i));
    }
  }
  final xs = byX.keys.toList()..sort();
  return [for (final x in xs) ChartKitStop(x, byX[x]!)];
}

/// Whether the x of the points with a value are finite and never decrease.
bool _ascending(ChartKitLineSeries s) {
  var prev = double.negativeInfinity;
  for (final p in s.points) {
    if (p.isGap) continue;
    if (!p.x.isFinite || p.x < prev) return false;
    prev = p.x;
  }
  return true;
}

/// The stops of series that each ascend in x, by walking them together: the
/// least x at the heads, with every mark standing on it.
List<ChartKitStop> _merged(
  List<ChartKitLineSeries> series,
  ChartKitMark Function(ChartKitLineSeries s, int i) mark,
) {
  final at = List<int>.filled(series.length, 0);
  int skipGaps(int k) {
    final pts = series[k].points;
    var i = at[k];
    while (i < pts.length && pts[i].isGap) {
      i++;
    }
    return at[k] = i;
  }

  final stops = <ChartKitStop>[];
  while (true) {
    var x = double.infinity;
    var any = false;
    for (var k = 0; k < series.length; k++) {
      final i = skipGaps(k);
      if (i < series[k].points.length) {
        any = true;
        final px = series[k].points[i].x;
        if (px < x) x = px;
      }
    }
    if (!any) return stops;
    final marks = <ChartKitMark>[];
    for (var k = 0; k < series.length; k++) {
      final pts = series[k].points;
      for (
        var i = skipGaps(k);
        i < pts.length && pts[i].x == x;
        i = skipGaps(k)
      ) {
        marks.add(mark(series[k], i));
        at[k] = i + 1;
      }
    }
    stops.add(ChartKitStop(x, marks));
  }
}
