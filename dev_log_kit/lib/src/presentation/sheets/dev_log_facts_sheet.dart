import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../strings/dev_log_strings.dart';
import '../widgets/dev_log_setting_row.dart';
import 'dev_log_sheet_frame.dart';

/// A switch for every fact the top of a call's page can show.
class DevLogFactsSheet extends StatelessWidget {
  const DevLogFactsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const DevLogFactsSheet(),
  );

  static String labelOf(DevLogStrings s, DevLogCallFact fact) => switch (fact) {
    DevLogCallFact.status => s.fieldStatus,
    DevLogCallFact.duration => s.fieldDuration,
    DevLogCallFact.size => s.fieldSize,
    DevLogCallFact.started => s.fieldStarted,
    DevLogCallFact.url => s.fieldUrl,
    DevLogCallFact.requestId => s.fieldRequestId,
    DevLogCallFact.number => s.fieldEntry,
    DevLogCallFact.operation => s.fieldOperation,
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    final s = context.devStrings;
    return ValueListenableBuilder<DevLogViewSettings>(
      valueListenable: controller.settings,
      builder: (context, settings, _) => DevLogSheetFrame(
        title: s.topFacts,
        children: [
          for (final fact in DevLogCallFact.values)
            DevLogSettingRow.toggle(
              key: ValueKey('dev-log-fact-${fact.name}'),
              label: labelOf(s, fact),
              on: settings.facts.contains(fact),
              onTap: () {
                final now = controller.settings.value;
                final facts = {...now.facts};
                if (!facts.remove(fact)) {
                  facts.add(fact);
                }
                controller.updateSettings(now.copyWith(facts: facts));
              },
            ),
        ],
      ),
    );
  }
}
