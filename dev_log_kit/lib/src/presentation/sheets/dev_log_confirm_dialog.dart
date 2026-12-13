import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../widgets/dev_log_button.dart';

/// "Clear the log?": nothing is deleted until the destructive button is
/// pressed. Pops `true` on confirm. A white card under a solid red band, the
/// app's own confirmation pattern.
class DevLogConfirmDialog extends StatelessWidget {
  const DevLogConfirmDialog({super.key});

  /// Asks; false when the tester cancels or dismisses.
  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const DevLogConfirmDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    final look = context.devLook;
    final theme = look.theme;
    final text = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: look.scheme.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: EdgeInsets.all(theme.spaceLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.dialogRadius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: theme.dialogMaxWidth),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: look.dangerBand,
                child: Padding(
                  padding: EdgeInsets.all(theme.spaceLg),
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: look.bandInk),
                      SizedBox(width: theme.spaceMd),
                      Expanded(
                        child: Text(
                          s.clearTitle,
                          style: text.titleLarge?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: look.bandInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(theme.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.clearBody,
                      style: text.bodyMedium?.copyWith(
                        color: look.scheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: theme.spaceXl),
                    // Equal widths, and equal heights when a label wraps.
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: DevLogButton(
                              label: s.cancel,
                              onPressed: () => Navigator.of(context).pop(false),
                            ),
                          ),
                          SizedBox(width: theme.spaceMd),
                          Expanded(
                            child: DevLogButton(
                              label: s.clearConfirm,
                              destructive: true,
                              filled: true,
                              onPressed: () => Navigator.of(context).pop(true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
