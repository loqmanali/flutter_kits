import 'package:flutter/foundation.dart' show immutable;

import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';

/// Which gestures move a chart's viewport, and the controller they drive.
/// Everything is off by default.
@immutable
final class ChartKitViewportGestures {
  const ChartKitViewportGestures({
    required this.controller,
    this.zoom = ChartKitZoom.none,
    this.pan = false,
    this.doubleTapReset = false,
  });

  /// The gestures a plot runs: null when it has no controller of its own
  /// from the caller and no gesture on, so nothing is added.
  static ChartKitViewportGestures? of({
    required ChartKitViewportController? given,
    required ChartKitViewportController Function() fallback,
    required ChartKitZoom zoom,
    required bool pan,
    required bool doubleTapReset,
  }) => given == null && zoom == ChartKitZoom.none && !pan
      ? null
      : ChartKitViewportGestures(
          controller: given ?? fallback(),
          zoom: zoom,
          pan: pan,
          doubleTapReset: doubleTapReset,
        );

  final ChartKitViewportController controller;

  /// Pinch (and the mouse wheel and a trackpad's pinch) zooms these axes.
  final ChartKitZoom zoom;

  /// A drag slides the window. With `dragSelects` also on, a one-finger drag
  /// selects while the chart shows all of its data and pans once zoomed.
  final bool pan;

  /// A double tap returns the window to the controller's `initial`. A
  /// recogniser that waits for the second tap delays a tap's own selection
  /// by `kDoubleTapTimeout`, so it is off unless asked for.
  final bool doubleTapReset;

  /// Whether any gesture moves the viewport.
  bool get enabled => zoom != ChartKitZoom.none || pan;
}
