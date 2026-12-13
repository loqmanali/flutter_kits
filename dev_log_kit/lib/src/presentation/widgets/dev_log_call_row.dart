import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import 'dev_log_endpoint.dart';
import 'dev_log_reveal_builder.dart';
import 'dev_log_row_frame.dart';
import 'dev_log_status_pill.dart';

/// One call in the list: method and path, then status, time taken, size and
/// when. Tapping opens it.
class DevLogCallRow extends StatelessWidget {
  const DevLogCallRow({super.key, required this.call, required this.onOpen});

  final ApiCall call;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    final meta = look.meta.copyWith(fontSize: 13);
    final body = call.responseBody;
    return DevLogRevealBuilder(
      builder: (context, c) {
        final query = call.query.isEmpty ? '' : '?${call.query}';
        final path = c.shown(call, '${call.path}$query');
        return DevLogRowFrame(
          onOpen: onOpen,
          label: '${call.method} $path, ${LogText.status(call)}',
          title: DevLogEndpoint(method: call.method, path: path),
          at: LogFormat.time(call.at).substring(0, 8),
          facts: [
            DevLogStatusPill(call),
            if (call.duration != null)
              Text(
                LogFormat.duration(call.duration!),
                textDirection: TextDirection.ltr,
                style: meta,
              ),
            if (body != null && body.bytes >= 0)
              Text(
                LogFormat.size(body.bytes),
                textDirection: TextDirection.ltr,
                style: meta,
              ),
            if (call.replay) Text(s.replay, style: meta),
            if (call.retriedAs != null)
              Text(
                s.retriedAs(LogFormat.isolate('#${call.retriedAs}')),
                style: meta,
              ),
          ],
        );
      },
    );
  }
}
