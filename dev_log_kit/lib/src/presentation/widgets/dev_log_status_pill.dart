import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../theme/dev_log_tone_kind.dart';
import 'dev_log_pill.dart';

/// `200 OK` as the server sent it, or why there is no status.
class DevLogStatusPill extends StatelessWidget {
  const DevLogStatusPill(this.call, {super.key});

  final ApiCall call;

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    final status = call.status;
    final text = status != null
        ? '$status ${call.statusMessage ?? ''}'.trim()
        : call.cancelled
        ? s.stateCancelled
        : call.phase == CallPhase.failed
        ? s.stateFailed
        : s.stateWaiting;
    return DevLogPill(text, kind: DevLogToneKind.ofCall(call));
  }
}
