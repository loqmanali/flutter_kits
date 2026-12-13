import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show
        GestureBinding,
        PointerDeviceKind,
        PointerScrollEvent,
        PointerSignalEvent;
import 'package:flutter/widgets.dart';

import 'chart_kit_plot_layout.dart';
import 'chart_kit_touch.dart';
import 'chart_kit_viewport.dart';
import 'chart_kit_viewport_controller.dart';
import 'chart_kit_viewport_gestures.dart';

/// Reports the point nearest the pointer, by x (or by [hitTest], when the
/// chart has one), while it is down or dragging horizontally (unless
/// [dragSelects] is off, which leaves horizontal drags to a parent that
/// scrolls and keeps taps), while a mouse hovers it ([hoverSelects]), and on
/// a long press ([longPress]); and reports a null index once it lifts, the
/// gesture is taken over (a vertical scroll) or the mouse leaves. A vertical
/// drag is left to the scroll view.
///
/// With [gestures] on, one scale recogniser replaces the horizontal drag:
/// two fingers (or a trackpad pinch, or the wheel) zoom the viewport about
/// the focal point; one finger selects, or pans once the chart is zoomed
/// and [ChartKitViewportGestures.pan] is on. A chart with no selection to
/// make ([selects] false) listens to those gestures only. The scale
/// recogniser claims every drag direction, so a zoomable chart inside a
/// vertical scroll view takes the drags that start on it.
///
/// Stateful only to remember that a long press is running and where a scale
/// began; no `setState`.
final class ChartKitTouchLayer extends StatefulWidget {
  const ChartKitTouchLayer({
    required this.layout,
    required this.xs,
    required this.onTouched,
    this.dragSelects = true,
    this.hoverSelects = true,
    this.longPress = false,
    this.cursor = MouseCursor.defer,
    this.hitTest,
    this.selects = true,
    this.gestures,
    super.key,
  });

  final ChartKitPlotLayout layout;
  final List<double> xs;
  final void Function(int? index, ChartKitTouchKind kind, Offset? position)
  onTouched;
  final bool dragSelects;
  final bool hoverSelects;
  final bool longPress;
  final MouseCursor cursor;

  /// What a point of the plot is over, when nearest-in-x is not the answer.
  final int? Function(ChartKitPlotLayout layout, Offset position)? hitTest;

  /// Whether touching selects; false leaves only the viewport gestures.
  final bool selects;
  final ChartKitViewportGestures? gestures;

  @override
  State<ChartKitTouchLayer> createState() => _ChartKitTouchLayerState();
}

final class _ChartKitTouchLayerState extends State<ChartKitTouchLayer> {
  bool _pressing = false;

  // Where the running scale began: the window, the focal point, how many
  // pointers, and whether this drag selects instead of moving the window.
  ChartKitViewport _from = const ChartKitViewport(minX: 0, maxX: 1);
  Offset _focalStart = Offset.zero;
  int _pointers = 0;
  bool _selecting = false;

  int? _hit(Offset local) => widget.hitTest != null
      ? widget.hitTest!(widget.layout, local)
      : widget.layout.nearestOf(widget.xs, local.dx);

  void _at(Offset local, ChartKitTouchKind kind) =>
      widget.onTouched(_hit(local), kind, local);

  void _end(ChartKitTouchKind kind) {
    if (_pressing) return;
    widget.onTouched(null, kind, null);
  }

  ChartKitViewportController get _view => widget.gestures!.controller;

  void _scaleStart(ScaleStartDetails d) {
    final g = widget.gestures!;
    _from = _view.window;
    _focalStart = d.localFocalPoint;
    _pointers = d.pointerCount;
    _selecting =
        widget.selects &&
        widget.dragSelects &&
        d.pointerCount == 1 &&
        !(g.pan && _view.isZoomed);
    if (_selecting) _at(d.localFocalPoint, ChartKitTouchKind.move);
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    final g = widget.gestures!;
    final zooming =
        g.zoom != ChartKitZoom.none && (d.pointerCount > 1 || d.scale != 1);
    if (_selecting && zooming) {
      _selecting = false;
      _end(ChartKitTouchKind.cancel);
    }
    if (_selecting) return _at(d.localFocalPoint, ChartKitTouchKind.move);
    if (!zooming && !g.pan) return;
    if (d.pointerCount != _pointers) {
      // A finger landed or lifted: the recogniser restarts its scale at 1.
      _from = _view.window;
      _focalStart = d.localFocalPoint;
      _pointers = d.pointerCount;
    }
    _view.scaleFrom(
      _from,
      data: widget.layout.data,
      focalStart: _focalStart,
      focal: g.pan ? d.localFocalPoint : _focalStart,
      scale: zooming ? d.scale : 1,
      zoomY: g.zoom == ChartKitZoom.xy,
    );
  }

  void _scaleEnd(ScaleEndDetails d) {
    if (_selecting) _end(ChartKitTouchKind.up);
    _selecting = false;
  }

  /// The wheel zooms about the cursor; it is claimed so the page behind the
  /// chart does not scroll as well.
  void _wheel(PointerSignalEvent e) {
    final g = widget.gestures;
    if (e is! PointerScrollEvent || g == null || g.zoom == ChartKitZoom.none) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(e, (_) {
      final layout = widget.layout;
      g.controller.zoomBy(
        math.exp(-e.scrollDelta.dy * .002),
        x: layout.xAt(e.localPosition.dx),
        y: g.zoom == ChartKitZoom.xy ? layout.yAt(e.localPosition.dy) : null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gestures;
    final moves = g != null && g.enabled;
    final selects = widget.selects;
    final drag = widget.dragSelects && selects && !moves;
    final longPress = widget.longPress && selects;
    final detector = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: selects
          ? (d) => _at(d.localPosition, ChartKitTouchKind.down)
          : null,
      onTapUp: selects ? (_) => _end(ChartKitTouchKind.up) : null,
      onTapCancel: selects ? () => _end(ChartKitTouchKind.cancel) : null,
      onDoubleTap: g != null && g.doubleTapReset ? g.controller.reset : null,
      onScaleStart: moves ? _scaleStart : null,
      onScaleUpdate: moves ? _scaleUpdate : null,
      onScaleEnd: moves ? _scaleEnd : null,
      onHorizontalDragStart: drag
          ? (d) => _at(d.localPosition, ChartKitTouchKind.move)
          : null,
      onHorizontalDragUpdate: drag
          ? (d) => _at(d.localPosition, ChartKitTouchKind.move)
          : null,
      onHorizontalDragEnd: drag ? (_) => _end(ChartKitTouchKind.up) : null,
      onHorizontalDragCancel: drag
          ? () => _end(ChartKitTouchKind.cancel)
          : null,
      onLongPressStart: longPress
          ? (d) {
              _pressing = true;
              _at(d.localPosition, ChartKitTouchKind.longPress);
            }
          : null,
      onLongPressEnd: longPress
          ? (_) {
              _pressing = false;
              widget.onTouched(null, ChartKitTouchKind.up, null);
            }
          : null,
      onLongPressCancel: longPress
          ? () {
              _pressing = false;
              widget.onTouched(null, ChartKitTouchKind.cancel, null);
            }
          : null,
    );
    return MouseRegion(
      cursor: widget.cursor,
      onHover: widget.hoverSelects && selects
          ? (e) {
              if (e.kind == PointerDeviceKind.mouse) {
                _at(e.localPosition, ChartKitTouchKind.hover);
              }
            }
          : null,
      onExit: widget.hoverSelects && selects
          ? (e) {
              if (e.kind == PointerDeviceKind.mouse) {
                widget.onTouched(null, ChartKitTouchKind.hoverExit, null);
              }
            }
          : null,
      child: g != null && g.zoom != ChartKitZoom.none
          ? Listener(
              behavior: HitTestBehavior.translucent,
              onPointerSignal: _wheel,
              child: detector,
            )
          : detector,
    );
  }
}
