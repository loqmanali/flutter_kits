import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import 'dev_log_reveal_builder.dart';

/// Builds with the entry [id] as it is now (null once it has left the log),
/// again whenever the store changes or the reveal switch moves: a call that
/// is still running fills its page in as it goes.
class DevLogEntryBuilder extends StatelessWidget {
  const DevLogEntryBuilder({
    super.key,
    required this.id,
    required this.builder,
  });

  final int id;
  final Widget Function(
    BuildContext context,
    DevLogController controller,
    LogEntry? entry,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    final store = context.devLog.store;
    return StreamBuilder<void>(
      stream: store.changes,
      builder: (context, _) => DevLogRevealBuilder(
        builder: (context, controller) =>
            builder(context, controller, store[id]),
      ),
    );
  }
}
