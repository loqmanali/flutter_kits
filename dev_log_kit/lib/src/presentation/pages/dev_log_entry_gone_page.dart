import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../widgets/dev_log_empty_state.dart';
import '../widgets/dev_log_page_frame.dart';

/// A detail screen whose entry was cleared or pushed out of a full log.
class DevLogEntryGonePage extends StatelessWidget {
  const DevLogEntryGonePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    return DevLogPageFrame(
      title: s.title,
      body: DevLogEmptyState(
        icon: Icons.history_toggle_off_rounded,
        title: s.entryGoneTitle,
        body: s.entryGoneBody,
      ),
    );
  }
}
