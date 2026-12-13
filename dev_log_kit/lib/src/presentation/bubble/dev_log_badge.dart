import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// The count of problems nobody has seen, `99+` above 99. It grows with the
/// text scale and pops when the count rises (not with reduced motion).
///
/// It sits above the app's Material, so every style is spelled out.
class DevLogBadge extends StatefulWidget {
  const DevLogBadge({super.key, required this.count});

  final int count;

  @override
  State<DevLogBadge> createState() => _DevLogBadgeState();
}

class _DevLogBadgeState extends State<DevLogBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this);

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 55),
  ]);

  @override
  void didUpdateWidget(DevLogBadge old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && !MediaQuery.disableAnimationsOf(context)) {
      _pop.duration = context.devLook.theme.popDuration;
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final scheme = look.scheme;
    final text = widget.count > 99 ? '99+' : '${widget.count}';
    // It grows with the text, up to 1.5: further it would cover the bubble's
    // own centre, the thing it sits on.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: ScaleTransition(
        scale: _scale.animate(_pop),
        child: Container(
          key: const ValueKey('dev-log-badge'),
          constraints: BoxConstraints(
            minWidth: look.theme.badgeMin,
            minHeight: look.theme.badgeMin,
          ),
          padding: EdgeInsetsDirectional.fromSTEB(
            look.theme.spaceXs,
            2,
            look.theme.spaceXs,
            2,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.error,
            borderRadius: BorderRadius.circular(look.theme.badgeMin),
            border: Border.all(color: scheme.surface, width: 1.5),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: scheme.onError,
              fontSize: look.theme.metaSize,
              height: 1,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
