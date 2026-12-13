import 'package:material_ui/material_ui.dart';

import 'photo_picker_config.dart';

/// [SnackBar]'s entrance animation, which its own timer waits out before it
/// starts counting (`ScaffoldMessengerState.build`). The ring has to wait the
/// same, or it empties half a second before the bar leaves and sits on zero —
/// which reads as a stuck countdown. Material's `_snackBarTransitionDuration`,
/// which is private, so it is repeated here.
const Duration _snackBarEntrance = Duration(milliseconds: 250);

/// The bar that offers the removal back, with the seconds left drawn on it.
///
/// Built on [SnackBar] because the framework already owns the timer, the
/// swipe-away and the screen-reader announcement; only the countdown and the
/// dark pill are ours.
void showUndoBar(
  BuildContext context, {
  required PhotoPickerLabels labels,
  required PhotoPickerConfig config,
  required VoidCallback onUndo,
}) {
  final scheme = Theme.of(context).colorScheme;
  final colors = config.resolve(scheme);

  ScaffoldMessenger.of(context)
    // Three quick removals should leave one undo, for the last of them — not
    // a queue of bars the person has to sit through.
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: config.undoWindow,
        // Material reads an action as "wait for the user" and makes the bar
        // persist (`SnackBar.persist` defaults to `action != null`), which
        // leaves it standing on the counter's zero. The countdown is the
        // promise; this is what keeps it.
        persist: false,
        backgroundColor: scheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsetsDirectional.only(
          start: 14,
          end: 8,
          top: 8,
          bottom: 8,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            UndoCountdown(duration: config.undoWindow, color: colors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                labels.photoRemoved,
                style: TextStyle(color: scheme.onInverseSurface),
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: labels.undo,
          // The accent, not the destructive colour: the bar is near-black, and
          // red on it is the pairing most likely to fail contrast.
          textColor: colors.accent,
          onPressed: onUndo,
        ),
      ),
    );
}

/// The ring that empties while the undo is still on offer, with the seconds
/// left in the middle of it — the bar says how long you have instead of
/// vanishing without warning.
///
/// A [TweenAnimationBuilder] rather than a controller: it runs once, forwards,
/// for exactly as long as the bar lives, and dies with it.
class UndoCountdown extends StatelessWidget {
  const UndoCountdown({required this.duration, required this.color, super.key});

  final Duration duration;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // With a screen reader on, Material never starts the dismiss timer — the
    // bar waits for the reader instead. A countdown would be describing a
    // clock that is not running.
    if (MediaQuery.accessibleNavigationOf(context)) {
      return const SizedBox.shrink();
    }

    final onBar = Theme.of(context).colorScheme.onInverseSurface;
    final seconds = duration.inSeconds;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: 0),
      duration: duration + _snackBarEntrance,
      // The default curve here is linear, which is the right one: an eased
      // countdown lies about how much time is left.
      builder: (context, value, _) => SizedBox(
        width: 26,
        height: 26,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: 2,
              backgroundColor: onBar.withValues(alpha: 0.24),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            Text(
              '${(value * seconds).ceil()}',
              // A number is left-to-right whatever the paragraph around it is.
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: onBar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
