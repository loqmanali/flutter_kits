import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import 'dev_log_call_row.dart';
import 'dev_log_event_row.dart';

/// A row of either kind.
class DevLogEntryRow extends StatelessWidget {
  const DevLogEntryRow({super.key, required this.entry, required this.onOpen});

  final LogEntry entry;
  final ValueChanged<LogEntry> onOpen;

  @override
  Widget build(BuildContext context) => switch (entry) {
    final ApiCall call => DevLogCallRow(call: call, onOpen: () => onOpen(call)),
    final AppEvent event => DevLogEventRow(
      event: event,
      onOpen: () => onOpen(event),
    ),
  };
}
