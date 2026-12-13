import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_button.dart';
import '../widgets/dev_log_filter_bar.dart';
import 'dev_log_option_tile.dart';
import 'dev_log_sheet_frame.dart';

/// The full list of what the log can show, with a check on the current one
/// and a Reset that goes back to everything.
class DevLogFilterSheet extends StatelessWidget {
  const DevLogFilterSheet({super.key});

  /// Opens the sheet above the log.
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const DevLogFilterSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    final s = context.devStrings;
    void choose(DevLogFilter filter) {
      controller.setFilter(filter);
      Navigator.of(context).pop();
    }

    return ValueListenableBuilder<DevLogView>(
      valueListenable: controller.view,
      builder: (context, view, _) => DevLogSheetFrame(
        title: s.filterSheetTitle,
        action: DevLogButton(
          label: s.filterReset,
          onPressed: view.filter == DevLogFilter.all
              ? null
              : () => choose(DevLogFilter.all),
        ),
        children: [
          for (final filter in DevLogFilter.values)
            DevLogOptionTile(
              label: DevLogFilterBar.labelOf(context, filter),
              selected: view.filter == filter,
              onTap: () => choose(filter),
            ),
        ],
      ),
    );
  }
}
