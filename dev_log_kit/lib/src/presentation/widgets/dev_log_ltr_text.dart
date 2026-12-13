import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A URL, a header, a JSON line: always left to right, also in Arabic, and
/// never cut: a long value wraps.
///
/// A single value starts at the row's start edge, so in Arabic it sits under
/// its label on the right. A [block] of code keeps its own left edge in every
/// language: the indentation of JSON and of a stack trace has to line up.
class DevLogLtrText extends StatelessWidget {
  const DevLogLtrText(this.text, {super.key, this.style, this.block = false});

  final String text;

  /// Defaults to the log's monospace style.
  final TextStyle? style;
  final bool block;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        style: style ?? context.devLook.mono,
        // Inside a left-to-right box, "end" is the right edge: the start
        // edge of an Arabic row.
        textAlign: rtl && !block ? TextAlign.end : TextAlign.start,
      ),
    );
  }
}
