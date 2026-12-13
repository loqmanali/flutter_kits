import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../strings/dev_log_strings.dart';
import '../theme/dev_log_tone_kind.dart';
import 'dev_log_ltr_text.dart';
import 'dev_log_pill.dart';
import 'dev_log_reveal_builder.dart';
import 'dev_log_row_frame.dart';

/// One event in the list: its message, then its kind, how often and when.
class DevLogEventRow extends StatelessWidget {
  const DevLogEventRow({super.key, required this.event, required this.onOpen});

  final AppEvent event;
  final VoidCallback onOpen;

  /// The word for an event kind.
  static String kindLabel(DevLogStrings s, DevEventKind kind) => switch (kind) {
    DevEventKind.navigation => s.eventNavigation,
    DevEventKind.session => s.eventSession,
    DevEventKind.bluetooth => s.eventBluetooth,
    DevEventKind.info => s.eventInfo,
    DevEventKind.error => s.eventError,
    DevEventKind.failure => s.eventFailure,
  };

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final label = kindLabel(context.devStrings, event.kind);
    final kind = DevLogToneKind.ofEvent(event);
    return DevLogRevealBuilder(
      builder: (context, c) {
        final message = c.shown(event, event.message);
        return DevLogRowFrame(
          onOpen: onOpen,
          label: '$label, $message',
          title: DevLogLtrText(message, style: look.monoBold),
          at: LogFormat.time(event.at).substring(0, 8),
          facts: [
            DevLogPill(label, kind: kind),
            if (event.repeats > 1)
              DevLogPill(
                LogFormat.isolate(context.devStrings.repeats(event.repeats)),
                kind: kind,
              ),
          ],
        );
      },
    );
  }
}
