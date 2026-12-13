import 'chart_kit_stop.dart';

/// What a plot's state remembers between frames and events: the stops' x
/// (worked out once per stops list) and the item (bar rod, stack segment) the
/// last pointer event was over, so moving to another item of the same stop
/// can be told from staying on it.
final class ChartKitPlotMemo {
  List<ChartKitStop>? _of;
  List<double> _xs = const [];

  /// The item the last pointer event was over; null for none.
  int? item;

  List<double> xsOf(List<ChartKitStop> stops) {
    if (!identical(_of, stops)) {
      _xs = [for (final s in _of = stops) s.x];
    }
    return _xs;
  }
}
