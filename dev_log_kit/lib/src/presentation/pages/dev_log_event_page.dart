import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_clipboard.dart';
import '../widgets/dev_log_code_panel.dart';
import '../widgets/dev_log_entry_builder.dart';
import '../widgets/dev_log_event_row.dart';
import '../widgets/dev_log_icon_button.dart';
import '../widgets/dev_log_info_card.dart';
import '../widgets/dev_log_ltr_text.dart';
import '../widgets/dev_log_page_frame.dart';
import '../widgets/dev_log_reveal_switch.dart';
import '../widgets/dev_log_section_title.dart';
import '../widgets/dev_log_share.dart';
import '../widgets/dev_log_text_chunks.dart';
import 'dev_log_entry_gone_page.dart';

/// One event in full: an uncaught error with its stack, a failed call that
/// never reached the wire, a screen change, a Bluetooth step.
class DevLogEventPage extends StatelessWidget {
  const DevLogEventPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    final look = context.devLook;
    return DevLogEntryBuilder(
      id: id,
      builder: (context, controller, entry) {
        if (entry is! AppEvent) {
          return const DevLogEntryGonePage();
        }
        final event = entry;
        final detail = event.detail == null || event.detail!.isEmpty
            ? null
            : controller.shown(event, event.detail!);
        final chunks = detail == null
            ? const <String>[]
            : DevLogTextChunks.split(detail);
        return DevLogPageFrame(
          title: DevLogEventRow.kindLabel(s, event.kind),
          actions: [
            DevLogIconButton(
              icon: Icons.copy_rounded,
              label: s.copyDetails,
              onPressed: () =>
                  DevLogClipboard.copy(context, controller.entryText(event)),
            ),
            Builder(
              builder: (button) => DevLogIconButton(
                icon: Icons.ios_share_rounded,
                label: s.shareEntry,
                onPressed: () =>
                    DevLogShare.text(button, controller.entryText(event)),
              ),
            ),
          ],
          body: SelectionArea(
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                look.theme.spaceLg,
                look.theme.spaceMd,
                look.theme.spaceLg,
                look.theme.spaceXl,
              ),
              children: [
                const DevLogRevealSwitch(),
                DevLogInfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DevLogLtrText(
                        controller.shown(event, event.message),
                        style: look.monoBold.copyWith(
                          color: event.isProblem
                              ? look.problemText
                              : look.scheme.onSurface,
                        ),
                      ),
                      SizedBox(height: look.theme.spaceSm),
                      // As the exported text heads an entry: its number, then
                      // when it happened.
                      DevLogLtrText(
                        '#${event.id}  ${LogFormat.stamp(event.at)}',
                        style: look.meta,
                      ),
                      if (event.repeats > 1) ...[
                        SizedBox(height: look.theme.spaceXs),
                        Text(
                          LogFormat.isolate(s.repeats(event.repeats)),
                          style: look.meta.copyWith(color: look.problemText),
                        ),
                      ],
                    ],
                  ),
                ),
                if (detail != null) ...[
                  DevLogSectionTitle(
                    s.sectionDetail,
                    onCopy: () => DevLogClipboard.copy(context, detail),
                  ),
                  for (var i = 0; i < chunks.length; i++)
                    DevLogCodePanel(chunks[i], last: i == chunks.length - 1),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
