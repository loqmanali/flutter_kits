import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'chart_kit_plot_layout.dart';
import 'chart_kit_scatter_index.dart';
import 'chart_kit_scatter_series.dart';
import 'chart_kit_scatter_shape.dart';

/// The points sharing one colour, radius and shape: drawn in one call.
final class ChartKitScatterBucket {
  ChartKitScatterBucket(
    this.color,
    this.radius,
    this.shape,
    this.ids,
    this._xs,
  );
  final Float64List _xs;
  final Color color;
  final double radius;
  final ChartKitScatterShape shape;

  /// Flat indices of the members, in drawing order.
  final Int32List ids;

  /// The same members by ascending x (ties by index), for a zoomed window.
  late final Int32List byX = Int32List.fromList(
    ids.toList()..sort((a, b) {
      final c = _xs[a].compareTo(_xs[b]);
      return c != 0 ? c : a.compareTo(b);
    }),
  );
}

/// Everything about a scatter's data that does not depend on the layout:
/// flat arrays (series in order, then points in order; the index every
/// selection and label speaks), the draw buckets, the x-then-y reading
/// order, and the data bounds. Non-finite points keep their index and are
/// neither drawn nor hit. Built once per data change.
final class ChartKitScatterModel {
  factory ChartKitScatterModel(List<ChartKitScatterSeries> series) {
    var n = 0;
    for (final s in series) {
      n += s.points.length;
    }
    final xs = Float64List(n);
    final ys = Float64List(n);
    final radii = Float64List(n);
    final colors = List<Color>.filled(n, const Color(0x00000000));
    final shapes = List<ChartKitScatterShape>.filled(
      n,
      ChartKitScatterShape.circle,
    );
    final groups = <(int, double, ChartKitScatterShape), List<int>>{};
    final colorOf = <(int, double, ChartKitScatterShape), Color>{};
    final finite = <int>[];
    var hash = series.length;
    var i = 0;
    for (final s in series) {
      for (final p in s.points) {
        xs[i] = p.x;
        ys[i] = p.y;
        radii[i] = math.max(0.0, s.radiusFor(p));
        colors[i] = p.color ?? s.color;
        shapes[i] = s.shape;
        hash = Object.hash(
          hash,
          p.x,
          p.y,
          radii[i],
          colors[i].toARGB32(),
          s.shape,
        );
        if (p.x.isFinite && p.y.isFinite && radii[i].isFinite) {
          finite.add(i);
          final key = (colors[i].toARGB32(), radii[i], s.shape);
          (groups[key] ??= []).add(i);
          colorOf[key] = colors[i];
        }
        i++;
      }
    }
    final order = Int32List.fromList(finite)
      ..sort((a, b) {
        final c = xs[a].compareTo(xs[b]);
        if (c != 0) return c;
        final d = ys[a].compareTo(ys[b]);
        return d != 0 ? d : a.compareTo(b);
      });
    return ChartKitScatterModel._(
      xs: xs,
      ys: ys,
      radii: radii,
      colors: colors,
      shapes: shapes,
      finite: Int32List.fromList(finite),
      order: order,
      buckets: [
        for (final e in groups.entries)
          ChartKitScatterBucket(
            colorOf[e.key]!,
            e.key.$2,
            e.key.$3,
            Int32List.fromList(e.value),
            xs,
          ),
      ],
      signature: hash,
    );
  }

  ChartKitScatterModel._({
    required this.xs,
    required this.ys,
    required this.radii,
    required this.colors,
    required this.shapes,
    required this.finite,
    required this.order,
    required this.buckets,
    required this.signature,
  });

  final Float64List xs;
  final Float64List ys;
  final Float64List radii;
  final List<Color> colors;
  final List<ChartKitScatterShape> shapes;

  /// Flat indices of the drawable points, ascending.
  final Int32List finite;

  /// The same, ordered by x, then y (the screen reader's order).
  final Int32List order;
  final List<ChartKitScatterBucket> buckets;

  /// Equal for equal data, so a rebuilt but unchanged list is not new data.
  final int signature;

  int get length => xs.length;

  double get maxRadius => finite.fold(0.0, (m, i) => math.max(m, radii[i]));

  double _bound(Float64List v, bool lo) {
    if (finite.isEmpty) return lo ? 0 : 1;
    return finite.fold(
      v[finite.first],
      (m, i) => lo ? math.min(m, v[i]) : math.max(m, v[i]),
    );
  }

  double get minX => _bound(xs, true);
  double get maxX => _bound(xs, false);
  double get minY => _bound(ys, true);
  double get maxY => _bound(ys, false);

  ChartKitScatterIndex? _index;
  ChartKitPlotLayout? _indexLayout;
  double? _indexHit;

  /// The hit grid for [layout], rebuilt only when the geometry changes.
  ChartKitScatterIndex indexFor(ChartKitPlotLayout layout, double hitRadius) {
    final cached = _index;
    if (cached != null &&
        _indexHit == hitRadius &&
        _indexLayout!.sameGeometry(layout)) {
      return cached;
    }
    final n = finite.length;
    final px = Float64List(n);
    final py = Float64List(n);
    final reach = Float64List(n);
    for (var k = 0; k < n; k++) {
      final i = finite[k];
      px[k] = layout.xOf(xs[i]);
      py[k] = layout.yOf(ys[i]);
      reach[k] = math.max(hitRadius, radii[i]);
    }
    _indexLayout = layout;
    _indexHit = hitRadius;
    return _index = ChartKitScatterIndex(
      px: px,
      py: py,
      reach: reach,
      ids: finite,
      cell: math.max(hitRadius, maxRadius),
    );
  }
}
