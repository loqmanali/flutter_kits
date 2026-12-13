import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/dev_log_persistence.dart';
import '../dev_log_context.dart';
import 'dev_log_bubble.dart';

/// The draggable bubble above every screen. It starts at the start edge,
/// below the middle; a drag moves it, and on release it settles on the nearer
/// side edge with a short spring. The place is kept through the controller's
/// settings, in directional units (-1 is the start edge), so it survives a
/// change of language.
class DevLogBubbleLayer extends StatefulWidget {
  const DevLogBubbleLayer({super.key, required this.onOpen});

  /// The bubble was tapped; [center] is where it is on screen.
  final ValueChanged<Offset> onOpen;

  @override
  State<DevLogBubbleLayer> createState() => _DevLogBubbleLayerState();
}

class _DevLogBubbleLayerState extends State<DevLogBubbleLayer>
    with SingleTickerProviderStateMixin {
  static const _home = Alignment(-1, 0.4);
  static const _spring = Cubic(0.25, 0.9, 0.35, 1.08);

  final GlobalKey _bubble = GlobalKey();
  final ValueNotifier<bool> _pressed = ValueNotifier(false);
  final ValueNotifier<Alignment> _place = ValueNotifier(_home);
  late final AnimationController _settle = AnimationController(vsync: this);
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _place.value = _read(
        context.devLog.loadSetting(DevLogPersistence.bubbleKey),
      );
    }
  }

  static Alignment _read(String? saved) {
    final parts = saved?.split(',') ?? const <String>[];
    final x = parts.length == 2 ? double.tryParse(parts[0]) : null;
    final y = parts.length == 2 ? double.tryParse(parts[1]) : null;
    if (x == null || y == null || !x.isFinite || !y.isFinite) {
      return _home;
    }
    return Alignment(x.clamp(-1.0, 1.0), y.clamp(-1.0, 1.0));
  }

  @override
  void dispose() {
    _settle.dispose();
    _pressed.dispose();
    _place.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails drag, Size free, bool rtl) {
    if (free.width <= 0 || free.height <= 0) {
      return;
    }
    _settle.stop();
    final dx = (rtl ? -drag.delta.dx : drag.delta.dx) * 2 / free.width;
    final dy = drag.delta.dy * 2 / free.height;
    final now = _place.value;
    _place.value = Alignment(
      (now.x + dx).clamp(-1.0, 1.0),
      (now.y + dy).clamp(-1.0, 1.0),
    );
  }

  void _release() {
    _pressed.value = false;
    final from = _place.value;
    final target = Alignment(from.x < 0 ? -1 : 1, from.y);
    unawaited(
      context.devLog.saveSetting(
        DevLogPersistence.bubbleKey,
        '${target.x},${target.y}',
      ),
    );
    if (MediaQuery.disableAnimationsOf(context) || from.x == target.x) {
      _place.value = target;
      return;
    }
    _settle
      ..duration = context.devLook.theme.settleDuration
      ..reset();
    final curve = CurvedAnimation(parent: _settle, curve: _spring);
    void step() => _place.value = Alignment(
      from.x + (target.x - from.x) * curve.value,
      from.y,
    );
    _settle
      ..addListener(step)
      ..forward().whenComplete(() {
        _settle.removeListener(step);
        _place.value = target;
      });
  }

  void _open() {
    final box = _bubble.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      widget.onOpen(box.localToGlobal(box.size.center(Offset.zero)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: EdgeInsets.all(look.theme.spaceSm),
      child: LayoutBuilder(
        builder: (context, box) {
          final free = Size(
            box.maxWidth - look.theme.bubbleSize,
            box.maxHeight - look.theme.bubbleSize,
          );
          return ValueListenableBuilder<Alignment>(
            valueListenable: _place,
            builder: (context, place, child) => Align(
              alignment: Alignment(rtl ? -place.x : place.x, place.y),
              child: child,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _open,
              onTapDown: (_) => _pressed.value = true,
              onTapCancel: () => _pressed.value = false,
              onPanUpdate: (drag) => _drag(drag, free, rtl),
              onPanEnd: (_) => _release(),
              onPanCancel: _release,
              // A node of its own, as large as the bubble: without
              // `container` the label would merge into the node above it.
              child: ValueListenableBuilder<int>(
                valueListenable: context.devLog.unseenProblems,
                builder: (context, unseen, _) => Semantics(
                  container: true,
                  button: true,
                  label: unseen > 0
                      ? '${s.bubbleOpen}. ${s.unseenProblems(unseen)}'
                      : s.bubbleOpen,
                  onTap: _open,
                  child: ExcludeSemantics(
                    child: KeyedSubtree(
                      key: _bubble,
                      child: DevLogBubble(unseen: unseen, pressed: _pressed),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
