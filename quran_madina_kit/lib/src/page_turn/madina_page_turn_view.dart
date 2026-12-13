import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import '../theme.dart';
import '../widget.dart';
import 'curl_painter.dart';
import 'madina_page_turn_controller.dart';

/// Live Quran text at rest; a short-lived textured paper mesh while turning.
/// Left-to-right advances the Mushaf. The first and last pages never wrap.
class MadinaPageTurnView extends StatefulWidget {
  const MadinaPageTurnView(
      {super.key,
      required this.page,
      required this.onPageChanged,
      required this.controller,
      required this.paperColor,
      required this.reverseColor,
      this.padding = const EdgeInsets.all(16)})
      : assert(page >= 1 && page <= 604);
  final int page;
  final ValueChanged<int> onPageChanged;
  final MadinaPageTurnController controller;
  final Color paperColor, reverseColor;
  final EdgeInsets padding;

  @override
  State<MadinaPageTurnView> createState() => _MadinaPageTurnViewState();
}

class _MadinaPageTurnViewState extends State<MadinaPageTurnView>
    with SingleTickerProviderStateMixin {
  final _keys = <int, GlobalKey>{};
  final _ready = <int>{};
  late final AnimationController _animation;
  ui.Image? _front, _back, _under;
  Offset? _corner, _target, _origin, _start, _end;
  Size _size = Size.zero;
  int? _destination;
  int _epoch = 0;
  bool _preparing = false, _pointerDown = false, _commit = false;
  bool _buttonTurn = false;
  MadinaConfig? _config;
  Brightness? _brightness;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 360))
      ..addListener(_tick)
      ..addStatusListener(_status);
    widget.controller.attach(_turn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final config = MadinaScope.of(context).config;
    final brightness = Theme.of(context).brightness;
    if (_config != config || _brightness != brightness) {
      _config = config;
      _brightness = brightness;
      _invalidate();
      _ready.clear();
      _keys.clear();
    }
    if (MediaQuery.disableAnimationsOf(context) && _destination != null) {
      final destination = _destination!;
      _invalidate();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPageChanged(destination);
      });
    }
  }

  @override
  void didUpdateWidget(MadinaPageTurnView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.detach();
      widget.controller.attach(_turn);
    }
    if (old.page != widget.page ||
        old.paperColor != widget.paperColor ||
        old.padding != widget.padding) {
      _invalidate();
      _keys.removeWhere((p, _) => (p - widget.page).abs() > 1);
      _ready.removeWhere((p) => (p - widget.page).abs() > 1);
    }
  }

  void _invalidate() {
    _epoch++;
    _animation.stop();
    _preparing = false;
    _pointerDown = false;
    _destination = null;
    _corner = _target = null;
    _front?.dispose();
    _back?.dispose();
    _under?.dispose();
    _front = _back = _under = null;
  }

  @override
  void dispose() {
    widget.controller.detach();
    _invalidate();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _prepare(int delta, Offset corner) async {
    if (_preparing || _front != null || _animation.isAnimating) return;
    final destination = widget.page + delta;
    if (destination < 1 ||
        destination > 604 ||
        !_ready.containsAll([widget.page, destination])) {
      return;
    }
    _preparing = true;
    final epoch = ++_epoch;
    ui.Image? front, under, back;
    try {
      final current = _keys[widget.page]?.currentContext?.findRenderObject();
      final next = _keys[destination]?.currentContext?.findRenderObject();
      if (current is! RenderRepaintBoundary || next is! RenderRepaintBoundary) {
        return;
      }
      // A ready signal is delivered after paint; wait once more for any font/layout invalidation.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || epoch != _epoch) return;
      front = await current.toImage(
          pixelRatio: MediaQuery.devicePixelRatioOf(context).clamp(1, 3));
      under = await next.toImage(pixelRatio: front.width / _size.width);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(widget.reverseColor, BlendMode.src);
      canvas.drawImage(front, Offset.zero,
          Paint()..color = widget.reverseColor.withValues(alpha: .22));
      final picture = recorder.endRecording();
      back = await picture.toImage(front.width, front.height);
      picture.dispose();
      if (!mounted || epoch != _epoch) return;
      setState(() {
        _front = front;
        _under = under;
        _back = back;
        _corner = corner;
        _target ??= corner;
        _destination = destination;
      });
      front = under = back = null;
    } catch (error, stack) {
      FlutterError.reportError(FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'quran_madina_kit',
          context: ErrorDescription('capturing a page for its turn')));
    } finally {
      front?.dispose();
      under?.dispose();
      back?.dispose();
      if (mounted && epoch == _epoch) _preparing = false;
    }
  }

  Future<void> _turn(int delta) async {
    if (_preparing || _front != null || _animation.isAnimating) return;
    final destination = widget.page + delta;
    if (destination < 1 || destination > 604) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onPageChanged(destination);
      return;
    }
    final corner = Offset(delta > 0 ? 0 : _size.width, _size.height);
    await _prepare(delta, corner);
    if (!mounted || _front == null) return;
    _settle(true, fromButton: true);
  }

  void _down(DragStartDetails details) {
    if (_front != null || _preparing) return;
    _pointerDown = true;
    _origin = details.localPosition;
    _corner = _target = null;
  }

  void _update(DragUpdateDetails details) {
    if (!_pointerDown || _origin == null) return;
    if (_corner == null) {
      if (details.delta.dx.abs() < .5) return;
      // Direction determines the destination, including swipes begun centrally.
      final delta = details.delta.dx > 0 ? 1 : -1;
      final destination = widget.page + delta;
      if (destination < 1 || destination > 604) {
        _pointerDown = false;
        return;
      }
      _corner = Offset(delta > 0 ? 0 : _size.width,
          _origin!.dy < _size.height / 2 ? 0 : _size.height);
      if (MediaQuery.disableAnimationsOf(context)) {
        _destination = destination;
      } else {
        final request = _epoch + 1;
        _prepare(delta, _corner!).then((_) {
          if (mounted && request == _epoch && !_pointerDown && _front != null) {
            _settle(_commit);
          }
        });
      }
    }
    setState(() {
      _target = _corner! + details.localPosition - _origin!;
    });
  }

  void _release({bool canceled = false}) {
    if (!_pointerDown) return;
    _pointerDown = false;
    final right = (_corner?.dx ?? 0) > 0;
    _commit = !canceled &&
        _target != null &&
        (right
            ? _target!.dx < _size.width * .55
            : _target!.dx > _size.width * .45);
    if (MediaQuery.disableAnimationsOf(context)) {
      final destination = _destination;
      _invalidate();
      if (_commit && destination != null && destination != widget.page) {
        widget.onPageChanged(destination);
      }
      return;
    }
    if (_front != null) _settle(_commit);
  }

  void _settle(bool commit, {bool fromButton = false}) {
    _buttonTurn = fromButton;
    _commit = commit;
    _start = _target ?? _corner;
    _end = commit
        ? Offset(_corner!.dx == 0 ? _size.width * 2.3 : -_size.width * 1.3,
            _corner!.dy)
        : _corner;
    _animation.duration =
        Duration(milliseconds: fromButton ? 650 : (commit ? 360 : 240));
    _animation.forward(from: 0);
  }

  void _tick() {
    if (mounted) {
      setState(() {
        _target = Offset.lerp(
            _start,
            _end,
            (_buttonTurn ? Curves.easeInOutCubic : Curves.easeOutCubic)
                .transform(_animation.value));
      });
    }
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final destination = _destination;
    final commit = _commit;
    setState(_invalidate);
    if (commit && destination != null) widget.onPageChanged(destination);
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final size = constraints.biggest;
        if (_size != size) {
          _size = size;
          _invalidate();
        }
        final pages = [
          if (widget.page > 1) widget.page - 1,
          if (widget.page < 604) widget.page + 1,
          widget.page
        ];
        return Semantics(
            label: 'صفحة ${widget.page} من ٦٠٤',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _down,
              onHorizontalDragUpdate: _update,
              onHorizontalDragEnd: (_) => _release(),
              onHorizontalDragCancel: () => _release(canceled: true),
              child: Stack(fit: StackFit.expand, children: [
                for (final p in pages)
                  ExcludeSemantics(
                      excluding: p != widget.page,
                      child: IgnorePointer(
                          ignoring: p != widget.page,
                          child: RepaintBoundary(
                              key: _keys.putIfAbsent(p, () => GlobalKey()),
                              child: ColoredBox(
                                  color: widget.paperColor,
                                  child: Padding(
                                      padding: widget.padding,
                                      child: FittedBox(
                                          fit: BoxFit.contain,
                                          child: QuranMadinaView(
                                              key: ValueKey(
                                                  '$p|${_config.hashCode}|$_brightness'),
                                              page: p,
                                              headless: true,
                                              onRendered: () => _ready.add(p),
                                              loading: const SizedBox(
                                                  width: 270,
                                                  height: 400)))))))),
                if (_front != null &&
                    _back != null &&
                    _under != null &&
                    _corner != null &&
                    _target != null)
                  Positioned.fill(
                      child: ExcludeSemantics(
                          child: CustomPaint(
                              painter: CurlPainter(
                                  front: _front!,
                                  back: _back!,
                                  under: _under!,
                                  corner: _corner!,
                                  target: _target!,
                                  shadow:
                                      Theme.of(context).colorScheme.shadow)))),
              ]),
            ));
      });
}
