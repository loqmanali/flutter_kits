/// The indices `[start, end)` of the items whose x lies in `lo..hi`, plus
/// [margin] on each side (the neighbour a line still runs to), found by
/// binary search over [n] items in ascending x. Null when an item probed has
/// no finite x, so the caller draws everything. O(log n).
({int start, int end})? chartKitWindowOf(
  int n,
  double Function(int index) xAt,
  double lo,
  double hi, {
  int margin = 1,
}) {
  var bad = false;
  int bound(bool Function(double x) before) {
    var a = 0, b = n;
    while (a < b) {
      final mid = (a + b) >> 1;
      final x = xAt(mid);
      if (!x.isFinite) {
        bad = true;
        return 0;
      }
      if (before(x)) {
        a = mid + 1;
      } else {
        b = mid;
      }
    }
    return a;
  }

  final first = bound((x) => x < lo);
  final last = bound((x) => x <= hi);
  if (bad) return null;
  return (
    start: (first - margin).clamp(0, n),
    end: (last + margin).clamp(0, n),
  );
}

final _ascending = Expando<bool>('chartKitAscending');

/// Whether the finite x of [items] never decrease; remembered per list, so a
/// list is walked once however many frames paint it. A list is treated as
/// immutable, as the specs are.
bool chartKitAscending<T>(List<T> items, double Function(T item) xOf) =>
    _ascending[items] ??= () {
      var prev = double.negativeInfinity;
      for (final item in items) {
        final x = xOf(item);
        if (!x.isFinite) continue;
        if (x < prev) return false;
        prev = x;
      }
      return true;
    }();
