import '../controller_exports.dart';
import '../strings/dev_log_strings.dart';
import 'dev_log_call_view.dart';
import 'dev_log_code_doc.dart';

/// The dark blocks of a call's page.
enum DevLogBlock { headers, body, error }

/// One row of a call's page. The page is a flat list of these, so only what is
/// on screen is built.
sealed class DevLogCallItem {
  DevLogCallItem();

  /// Closes its block: the bottom corners are round.
  bool last = false;
}

final class DevLogTopItem extends DevLogCallItem {}

final class DevLogTitleItem extends DevLogCallItem {
  DevLogTitleItem(this.block, {required this.open, this.count, this.copy});

  final DevLogBlock block;
  final bool open;
  final int? count;

  /// What the block's copy button takes, made when it is pressed.
  final String Function()? copy;
}

final class DevLogHeaderItem extends DevLogCallItem {
  DevLogHeaderItem(this.index);

  final int index;
}

/// A sentence of the log's own ([code] false) or a technical one.
final class DevLogNoteItem extends DevLogCallItem {
  DevLogNoteItem(this.text, {this.code = false});

  final String text;
  final bool code;
}

final class DevLogLineItem extends DevLogCallItem {
  DevLogLineItem(this.line);

  final int line;
}

/// Everything the page of [call] lists for [state].
List<DevLogCallItem> devLogCallItems({
  required ApiCall call,
  required DevLogCallState state,
  required DevLogViewSettings settings,
  required DevLogCodeDoc? doc,
  required DevLogController controller,
  required DevLogStrings strings,
}) {
  final out = <DevLogCallItem>[DevLogTopItem()];
  void block(DevLogTitleItem title, List<DevLogCallItem> rows) {
    final items = [title, if (title.open) ...rows];
    items.last.last = true;
    out.addAll(items);
  }

  final response = state.response;
  if (response && call.error != null) {
    final error = controller.shown(
      call,
      '${call.errorType ?? 'error'}: ${call.error}',
    );
    block(DevLogTitleItem(DevLogBlock.error, open: true, copy: () => error), [
      DevLogNoteItem(error, code: true),
    ]);
  }
  if (response && call.status == null) {
    if (call.error == null) {
      block(DevLogTitleItem(DevLogBlock.error, open: true), [
        DevLogNoteItem(strings.noResponseTitle),
      ]);
    }
    return out;
  }

  final headers = response ? call.responseHeaders : call.requestHeaders;
  block(
    DevLogTitleItem(
      DevLogBlock.headers,
      open: state.headersOpen ?? settings.headersOpen,
      count: headers.length,
      copy: headers.isEmpty
          ? null
          : () => controller.shown(call, LogText.headerLines(headers)),
    ),
    [for (var i = 0; i < headers.length; i++) DevLogHeaderItem(i)],
  );

  final body = response ? call.responseBody : call.requestBody;
  final text = body?.text ?? '';
  block(
    DevLogTitleItem(
      DevLogBlock.body,
      open: state.bodyOpen,
      copy: text.isEmpty ? null : () => controller.shown(call, text),
    ),
    [
      if (response && call.bodyAborted) DevLogNoteItem(strings.flagAborted),
      if (body == null)
        DevLogNoteItem(strings.noBody)
      else ...[
        if (body.truncated) DevLogNoteItem(strings.truncated),
        if (body.truncated || body.kind == BodyKind.binary)
          DevLogNoteItem(LogText.bodyFacts(body), code: true),
        if (text.isEmpty && body.kind != BodyKind.binary)
          DevLogNoteItem(strings.noBody),
        if (text.isNotEmpty && doc != null)
          for (final line in doc.visible(settings.jsonDepth, state.toggled))
            DevLogLineItem(line),
      ],
    ],
  );
  return out;
}
