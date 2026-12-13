import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_badge.dart';

/// The bug button: a disc with the badge of unseen problems on its end
/// corner, and a subtle press scale (not with reduced motion).
class DevLogBubble extends StatelessWidget {
  const DevLogBubble({super.key, required this.unseen, required this.pressed});

  final int unseen;
  final ValueListenable<bool> pressed;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final scheme = look.scheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: look.theme.bubbleSize,
      child: Stack(
        children: [
          Center(
            child: ValueListenableBuilder<bool>(
              valueListenable: pressed,
              builder: (context, down, child) => AnimatedScale(
                scale: down ? 0.92 : 1,
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 90),
                child: child,
              ),
              child: Container(
                key: const ValueKey('dev-log-bubble'),
                width: look.theme.bubbleDisc,
                height: look.theme.bubbleDisc,
                decoration: BoxDecoration(
                  color: scheme.inverseSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.bug_report_outlined,
                  size: 24,
                  color: scheme.onInverseSurface,
                ),
              ),
            ),
          ),
          if (unseen > 0)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: DevLogBadge(count: unseen),
            ),
        ],
      ),
    );
  }
}
