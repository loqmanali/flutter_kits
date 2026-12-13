import 'package:material_ui/material_ui.dart';

import '../call/dev_log_call_dock.dart';
import '../call/dev_log_call_items.dart';
import '../call/dev_log_call_list.dart';
import '../call/dev_log_call_view.dart';
import '../call/dev_log_find_bar.dart';
import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_entry_builder.dart';
import '../widgets/dev_log_page_frame.dart';
import '../widgets/dev_log_settings_button.dart';
import 'dev_log_entry_gone_page.dart';

/// One call: what was sent or what came back, one side at a time. It follows
/// the call while it is still running.
class DevLogCallPage extends StatefulWidget {
  const DevLogCallPage({super.key, required this.id});

  final int id;

  @override
  State<DevLogCallPage> createState() => _DevLogCallPageState();
}

class _DevLogCallPageState extends State<DevLogCallPage> {
  late final DevLogCallView _view;

  @override
  void initState() {
    super.initState();
    // Not a lazy field: a page whose entry is gone would first read it in
    // dispose.
    _view = DevLogCallView(
      response: context.devLog.settings.value.openResponse,
    );
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DevLogEntryBuilder(
    id: widget.id,
    builder: (context, controller, entry) => entry is! ApiCall
        ? const DevLogEntryGonePage()
        : ListenableBuilder(
            listenable: Listenable.merge([controller.settings, _view]),
            builder: (context, _) =>
                _CallScaffold(call: entry, controller: controller, view: _view),
          ),
  );
}

class _CallScaffold extends StatelessWidget {
  const _CallScaffold({
    required this.call,
    required this.controller,
    required this.view,
  });

  final ApiCall call;
  final DevLogController controller;
  final DevLogCallView view;

  @override
  Widget build(BuildContext context) {
    final s = context.devStrings;
    final settings = controller.settings.value;
    final state = view.value;
    final body = state.response ? call.responseBody : call.requestBody;
    final doc = body == null || body.text.isEmpty ? null : view.doc(body);
    final headers = state.response ? call.responseHeaders : call.requestHeaders;
    void search(String query) => view.find(
      query,
      headers: [
        for (final h in headers)
          '${h.name}: ${controller.shown(call, h.value)}',
      ],
      body: [
        if (doc != null)
          for (final line in doc.lines) controller.shown(call, line),
      ],
      depth: settings.jsonDepth,
    );

    return DevLogPageFrame(
      title: s.callTitle,
      actions: const [DevLogSettingsButton()],
      bottom: !state.finding
          ? null
          : DevLogFindBar(
              text: view.query,
              match: state.match,
              matches: state.matches.length,
              onChanged: search,
              onStep: (by) => state.matches.isEmpty
                  ? search(view.query.text)
                  : view.step(by, depth: settings.jsonDepth),
              onClose: view.closeFind,
            ),
      footer: DevLogCallDock(call: call, controller: controller, view: view),
      body: DevLogCallList(
        items: devLogCallItems(
          call: call,
          state: state,
          settings: settings,
          doc: doc,
          controller: controller,
          strings: s,
        ),
        call: call,
        controller: controller,
        settings: settings,
        view: view,
        doc: doc,
      ),
    );
  }
}
