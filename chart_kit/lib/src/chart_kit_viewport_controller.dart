import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'chart_kit_viewport.dart';

/// Owns the [ChartKitViewport] of a chart: pass the same controller to a
/// chart and it shows [window]; call [zoomTo], [panBy], [reset] or [fit] and
/// it repaints. The window is always clamped to the data's bounds, which the
/// chart reports through [attach], and to [minSpan] / [maxSpan] (x units;
/// the y span is limited by the same ratio).
///
/// A chart given no controller makes its own when a zoom or pan gesture is
/// on, so a controller is only needed to drive or read the window from code.
final class ChartKitViewportController extends ChangeNotifier {
  ChartKitViewportController({this.initial, this.minSpan, this.maxSpan})
    : _view = initial;

  /// What [reset] returns to; null is the whole data.
  final ChartKitViewport? initial;

  /// The narrowest and widest x span the window may take; null leaves the
  /// least a millionth of the data and the most the data itself.
  final double? minSpan;
  final double? maxSpan;

  ChartKitViewport? _view;
  ChartKitViewport? _bounds;

  /// The data's bounds, set by the chart while it builds. Never notifies: a
  /// window outside new bounds is clamped when read.
  void attach(ChartKitViewport bounds) => _bounds = bounds;

  /// The window as asked for, clamped to the bounds; the whole data when
  /// none was asked for. Always carries y once bounds are attached.
  ChartKitViewport get window {
    final b = _bounds;
    if (b == null) {
      return _view ?? const ChartKitViewport(minX: 0, maxX: 1);
    }
    return _clamp(_view ?? b, b);
  }

  /// Whether the window is narrower than the data on either axis.
  bool get isZoomed {
    final b = _bounds;
    return b != null && window != _clamp(b, b);
  }

  ChartKitViewport _clamp(ChartKitViewport v, ChartKitViewport b) {
    final least = math.min(minSpan ?? b.spanX * 1e-6, b.spanX);
    final most = math.min(maxSpan ?? b.spanX, b.spanX);
    final (minX, maxX) = _fit(v.minX, v.maxX, b.minX, b.maxX, least, most);
    final by = b.spanY;
    if (by == null) return ChartKitViewport(minX: minX, maxX: maxX);
    // The value axis is limited by the same ratios as the time axis.
    final k = b.spanX > 0 ? by / b.spanX : 1.0;
    final (minY, maxY) = _fit(
      v.minY ?? b.minY!,
      v.maxY ?? b.maxY!,
      b.minY!,
      b.maxY!,
      least * k,
      most * k,
    );
    return ChartKitViewport(minX: minX, maxX: maxX, minY: minY, maxY: maxY);
  }

  /// [lo]..[hi] with its span held in [least]..[most], then slid into
  /// [from]..[to]; a non-finite or empty window is the whole range.
  static (double, double) _fit(
    double lo,
    double hi,
    double from,
    double to,
    double least,
    double most,
  ) {
    if (!(hi > lo) || !lo.isFinite || !hi.isFinite) return (from, to);
    final span = (hi - lo).clamp(math.min(least, most), most);
    var start = (lo + hi) / 2 - span / 2;
    if (start < from) start = from;
    if (start + span > to) start = to - span;
    return (start, start + span);
  }

  void _set(ChartKitViewport? next) {
    final b = _bounds;
    final clamped = next == null || b == null ? next : _clamp(next, b);
    final before = window;
    _view = clamped;
    // The same window under another name (the whole data) changes nothing.
    if (window == before) return;
    notifyListeners();
  }

  /// Shows [viewport] (clamped to the data and to the span limits).
  void zoomTo(ChartKitViewport viewport) => _set(viewport);

  /// Slides the window by [dx] and [dy] data units (positive is toward larger
  /// x and larger y); it stops at the data's edge.
  void panBy(double dx, [double dy = 0]) {
    final w = window;
    _set(
      ChartKitViewport(
        minX: w.minX + dx,
        maxX: w.maxX + dx,
        minY: w.minY == null ? null : w.minY! + dy,
        maxY: w.maxY == null ? null : w.maxY! + dy,
      ),
    );
  }

  /// Zooms by [factor] (above 1 in) keeping the data point ([x], [y]) where
  /// it stands; [y] null leaves the value axis alone.
  void zoomBy(double factor, {required double x, double? y}) {
    final w = window;
    ChartKitViewport scaled() {
      final sx = w.spanX / factor;
      final fx = w.spanX == 0 ? .5 : (x - w.minX) / w.spanX;
      final spanY = w.spanY;
      if (y == null || spanY == null) {
        return ChartKitViewport(
          minX: x - fx * sx,
          maxX: x - fx * sx + sx,
          minY: w.minY,
          maxY: w.maxY,
        );
      }
      final sy = spanY / factor;
      final fy = spanY == 0 ? .5 : (y - w.minY!) / spanY;
      return ChartKitViewport(
        minX: x - fx * sx,
        maxX: x - fx * sx + sx,
        minY: y - fy * sy,
        maxY: y - fy * sy + sy,
      );
    }

    _set(scaled());
  }

  /// A pinch or drag: the window [from] scaled by [scale] about the data
  /// under [focalStart] (in [data] pixels), so that data point ends up under
  /// [focal]. [zoomY] scales y too; the focal always moves both axes.
  void scaleFrom(
    ChartKitViewport from, {
    required Rect data,
    required Offset focalStart,
    required Offset focal,
    required double scale,
    bool zoomY = false,
  }) {
    if (!(scale > 0) || data.width <= 0) return;
    final sx = from.spanX / scale;
    final ax =
        from.minX + (focalStart.dx - data.left) / data.width * from.spanX;
    final minX = ax - (focal.dx - data.left) / data.width * sx;
    final spanY = from.spanY;
    if (spanY == null || data.height <= 0) {
      return _set(
        ChartKitViewport(
          minX: minX,
          maxX: minX + sx,
          minY: from.minY,
          maxY: from.maxY,
        ),
      );
    }
    final sy = zoomY ? spanY / scale : spanY;
    final ay = from.maxY! - (focalStart.dy - data.top) / data.height * spanY;
    final maxY = ay + (focal.dy - data.top) / data.height * sy;
    _set(
      ChartKitViewport(
        minX: minX,
        maxX: minX + sx,
        minY: maxY - sy,
        maxY: maxY,
      ),
    );
  }

  /// Back to [initial] (the whole data when none was given).
  void reset() => _set(initial);

  /// Shows the whole data.
  void fit() => _set(null);
}
