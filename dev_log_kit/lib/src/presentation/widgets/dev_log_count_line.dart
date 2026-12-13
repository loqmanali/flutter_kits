import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';

/// "12 entries · 2 problems", and how many old ones the full log dropped.
class DevLogCountLine extends StatelessWidget {
  const DevLogCountLine({super.key, required this.entries});

  final List<LogEntry> entries;

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    final dropped = context.devLog.store.dropped;
    return Text(
      [
        s.count(entries.length, entries.where((e) => e.isProblem).length),
        if (dropped > 0) s.dropped(dropped),
      ].join(' · '),
      style: context.devLook.meta,
    );
  }
}
