import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../sheets/dev_log_confirm_dialog.dart';
import '../sheets/dev_log_export_sheet.dart';
import '../widgets/dev_log_action_bar.dart';
import '../widgets/dev_log_clipboard.dart';
import '../widgets/dev_log_count_line.dart';
import '../widgets/dev_log_empty_state.dart';
import '../widgets/dev_log_entry_row.dart';
import '../widgets/dev_log_filter_bar.dart';
import '../widgets/dev_log_group_header.dart';
import '../widgets/dev_log_icon_button.dart';
import '../widgets/dev_log_list_item.dart';
import '../widgets/dev_log_page_frame.dart';
import '../widgets/dev_log_search_field.dart';
import '../widgets/dev_log_session_card.dart';
import '../widgets/dev_log_settings_button.dart';
import '../widgets/dev_log_share.dart';
import 'dev_log_call_page.dart';
import 'dev_log_event_page.dart';

/// The developer log: every call and event of this run, newest first, with a
/// search, filters, Export, Settings, Clear and Copy all.
class DevLogListPage extends StatefulWidget {
  const DevLogListPage({super.key});

  @override
  State<DevLogListPage> createState() => _DevLogListPageState();
}

class _DevLogListPageState extends State<DevLogListPage> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.devLog.view.value.query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(LogEntry entry) => unawaited(
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => switch (entry) {
          ApiCall() => DevLogCallPage(id: entry.id),
          AppEvent() => DevLogEventPage(id: entry.id),
        },
      ),
    ),
  );

  Future<void> _clear() async {
    final controller = context.devLog;
    if (!await DevLogConfirmDialog.show(context)) {
      return;
    }
    controller.clear();
    controller.markAllSeen();
  }

  Future<void> _copyAll() {
    final controller = context.devLog;
    final entries = controller.view.value.entries;
    // Oldest first, as the exported file reads.
    final text = [for (final e in entries.reversed) controller.entryText(e)];
    return DevLogClipboard.copy(
      context,
      text.join('\n\n'),
      message: context.devStrings.copiedAll(entries.length),
    );
  }

  Future<void> _export(BuildContext button) async {
    final controller = context.devLog;
    final s = context.devStrings;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final filtered = await DevLogExportSheet.show(
      context,
      shown: controller.view.value.entries.length,
    );
    if (filtered == null || !button.mounted) {
      return;
    }
    try {
      final result = await controller.export(
        filtered: filtered,
        origin: DevLogShare.rectOf(button),
      );
      messenger?.showSnackBar(
        SnackBar(content: Text(s.exportDone(result.entries))),
      );
    } on Exception {
      messenger?.showSnackBar(SnackBar(content: Text(s.exportFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    final s = context.devStrings;
    final look = context.devLook;
    final gap = EdgeInsetsDirectional.fromSTEB(
      look.theme.spaceLg,
      0,
      look.theme.spaceLg,
      look.theme.spaceMd,
    );
    return ValueListenableBuilder<DevLogView>(
      valueListenable: controller.view,
      builder: (context, view, _) {
        final items = DevLogListItem.group(view.entries);
        return DevLogPageFrame(
          title: s.title,
          actions: [
            Builder(
              builder: (button) => DevLogIconButton(
                icon: Icons.ios_share_rounded,
                label: s.export,
                onPressed: view.total == 0
                    ? null
                    : () => unawaited(_export(button)),
              ),
            ),
            const DevLogSettingsButton(),
          ],
          footer: DevLogActionBar(
            onClear: view.total == 0 ? null : () => unawaited(_clear()),
            onCopyAll: view.entries.isEmpty
                ? null
                : () => unawaited(_copyAll()),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: gap,
                child: DevLogSearchField(controller: _search),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: gap,
                      sliver: SliverList.list(
                        children: [
                          const DevLogFilterBar(),
                          SizedBox(height: look.theme.spaceMd),
                          const DevLogSessionCard(),
                          SizedBox(height: look.theme.spaceMd),
                          DevLogCountLine(entries: view.entries),
                        ],
                      ),
                    ),
                    if (items.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: DevLogEmptyState(
                          icon: view.total == 0
                              ? Icons.bug_report_outlined
                              : Icons.search_off_rounded,
                          title: view.total == 0
                              ? s.emptyTitle
                              : s.noMatchTitle,
                          body: view.total == 0 ? s.emptyBody : s.noMatchBody,
                        ),
                      )
                    else
                      SliverList.builder(
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final entry = item.entry;
                          return entry == null
                              ? DevLogGroupHeader(
                                  moment: item.header!,
                                  isDay: item.isDay,
                                  now: controller.now(),
                                )
                              : DevLogEntryRow(
                                  key: ValueKey(entry.id),
                                  entry: entry,
                                  onOpen: _open,
                                );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
