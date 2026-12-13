import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../sheets/dev_log_filter_sheet.dart';
import 'dev_log_chip.dart';

/// The quick filters as chips that wrap (never a strip cut at the screen's
/// edge), and a button for the full list, Bluetooth included.
class DevLogFilterBar extends StatelessWidget {
  const DevLogFilterBar({super.key});

  static const _quick = [
    DevLogFilter.all,
    DevLogFilter.problems,
    DevLogFilter.calls,
    DevLogFilter.events,
  ];

  /// The word for [filter].
  static String labelOf(BuildContext context, DevLogFilter filter) {
    final s = context.devStrings;
    return switch (filter) {
      DevLogFilter.all => s.filterAll,
      DevLogFilter.problems => s.filterProblems,
      DevLogFilter.calls => s.filterCalls,
      DevLogFilter.events => s.filterEvents,
      DevLogFilter.bluetooth => s.filterBluetooth,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    final theme = context.devLook.theme;
    return ValueListenableBuilder<DevLogView>(
      valueListenable: controller.view,
      builder: (context, view, _) => Wrap(
        spacing: theme.spaceSm,
        runSpacing: theme.spaceSm,
        children: [
          for (final filter in _quick)
            DevLogChip(
              label: labelOf(context, filter),
              selected: view.filter == filter,
              onTap: () => controller.setFilter(filter),
            ),
          DevLogChip(
            label: view.filter == DevLogFilter.bluetooth
                ? labelOf(context, view.filter)
                : context.devStrings.filterButton,
            icon: Icons.tune_rounded,
            selected: view.filter == DevLogFilter.bluetooth,
            onTap: () => DevLogFilterSheet.show(context),
          ),
        ],
      ),
    );
  }
}
