import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import 'dev_log_block_row.dart';
import 'dev_log_block_title.dart';
import 'dev_log_call_items.dart';
import 'dev_log_call_top.dart';
import 'dev_log_call_view.dart';
import 'dev_log_code_doc.dart';
import 'dev_log_code_line.dart';
import 'dev_log_header_row.dart';
import 'dev_log_note_row.dart';

/// The page of a call as one lazy list. After a search it is anchored on the
/// hit (the scroll view's `center`), so no row above has to be measured.
class DevLogCallList extends StatelessWidget {
  const DevLogCallList({
    super.key,
    required this.items,
    required this.call,
    required this.controller,
    required this.settings,
    required this.view,
    required this.doc,
  });

  final List<DevLogCallItem> items;
  final ApiCall call;
  final DevLogController controller;
  final DevLogViewSettings settings;
  final DevLogCallView view;
  final DevLogCodeDoc? doc;

  static const _center = ValueKey('dev-log-call-center');

  static bool _at(DevLogCallItem item, DevLogSpot? spot) => switch (item) {
    DevLogHeaderItem(:final index) =>
      spot != null && spot.header && spot.index == index,
    DevLogLineItem(:final line) =>
      spot != null && !spot.header && spot.index == line,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final state = view.value;
    final pivot = state.pivot;
    var at = items.indexWhere((item) => _at(item, pivot));
    // Folded away since: stay on the line that now holds it.
    if (at < 0 && pivot != null && !pivot.header) {
      at = items.lastIndexWhere(
        (item) => item is DevLogLineItem && item.line <= pivot.index,
      );
    }
    final from = at < 0 ? 0 : at;
    return SelectionArea(
      child: CustomScrollView(
        key: ValueKey((state.response, state.jumps)),
        center: _center,
        slivers: [
          SliverList.builder(
            itemCount: from,
            itemBuilder: (_, i) => _Row(list: this, item: items[from - 1 - i]),
          ),
          SliverList.builder(
            key: _center,
            itemCount: items.length - from,
            itemBuilder: (_, i) => _Row(list: this, item: items[from + i]),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.list, required this.item});

  final DevLogCallList list;
  final DevLogCallItem item;

  @override
  Widget build(BuildContext context) {
    final DevLogCallList(:call, :controller, :settings, :view, :doc) = list;
    final size = settings.textSize.toDouble();
    final found = DevLogCallList._at(item, view.value.found);
    switch (item) {
      case DevLogTopItem():
        return DevLogCallTop(
          call: call,
          controller: controller,
          facts: settings.facts,
        );
      case final DevLogTitleItem title:
        return DevLogBlockRow(
          first: true,
          last: title.last,
          child: DevLogBlockTitle(
            title,
            onToggle: () => title.block == DevLogBlock.headers
                ? view.headers(open: !title.open)
                : view.body(open: !title.open),
          ),
        );
      case DevLogHeaderItem(:final index):
        final header = view.value.response
            ? call.responseHeaders[index]
            : call.requestHeaders[index];
        return DevLogBlockRow(
          last: item.last,
          found: found,
          child: DevLogHeaderRow(
            name: header.name,
            value: controller.shown(call, header.value),
            textSize: size,
          ),
        );
      case DevLogNoteItem(:final text, :final code):
        return DevLogBlockRow(
          last: item.last,
          child: DevLogNoteRow(text, code: code, textSize: size),
        );
      case DevLogLineItem(:final line):
        final body = view.value.response
            ? call.responseBody!
            : call.requestBody!;
        final opens = doc!.opens(line);
        return DevLogBlockRow(
          last: item.last,
          found: found,
          child: DevLogCodeLine(
            key: ValueKey('dev-log-line-$line'),
            text: controller.shown(call, doc.lines[line]),
            level: doc.levels[line],
            json: body.kind == BodyKind.json,
            wrap: settings.wrap,
            textSize: size,
            folded: opens
                ? doc.folded(line, settings.jsonDepth, view.value.toggled)
                : null,
            tail: opens ? doc.foldTail(line) : '',
            onFold: opens ? () => view.fold(line) : null,
          ),
        );
    }
  }
}
