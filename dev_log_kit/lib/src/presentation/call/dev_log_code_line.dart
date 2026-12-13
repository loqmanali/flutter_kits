import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_json_spans.dart';

/// One line of a body. A line that opens an object or a list folds it: the
/// whole line is the target.
class DevLogCodeLine extends StatelessWidget {
  const DevLogCodeLine({
    super.key,
    required this.text,
    required this.level,
    required this.json,
    required this.wrap,
    required this.textSize,
    this.folded,
    this.tail = '',
    this.onFold,
  });

  /// The line, credentials as they are to be shown.
  final String text;
  final int level;
  final bool json;
  final bool wrap;
  final double textSize;

  /// Null for a line that opens nothing.
  final bool? folded;

  /// What follows a folded line.
  final String tail;
  final VoidCallback? onFold;

  /// Deeper lines indent no further, so the text keeps room on a phone.
  static const _maxIndent = 10;
  static const _gutter = 22.0;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final colors = context.devCode;
    final shown = json ? text.trimLeft() : text;
    final indent = json
        ? math.min(level, _maxIndent) *
              MediaQuery.textScalerOf(context).scale(textSize) *
              1.2
        : 0.0;
    final line = Text.rich(
      TextSpan(
        children: [
          if (json)
            ...DevLogJsonSpans.of(shown, colors)
          else
            TextSpan(
              text: shown,
              style: TextStyle(
                color: shown.contains('«redacted') ? colors.masked : colors.ink,
              ),
            ),
          if (folded ?? false)
            TextSpan(
              text: tail,
              style: TextStyle(color: colors.punctuation),
            ),
        ],
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      softWrap: wrap,
      style: look.mono.copyWith(fontSize: textSize),
    );
    return InkWell(
      onTap: onFold,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 2, 0, 2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 20),
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _gutter,
                child: folded == null
                    ? null
                    : Icon(
                        folded!
                            ? Icons.keyboard_arrow_right_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        textDirection: TextDirection.ltr,
                        size: 18,
                        color: colors.punctuation,
                      ),
              ),
              SizedBox(width: indent),
              Expanded(
                // ponytail: with wrap off each line scrolls on its own; share
                // one offset across the block if reading columns matters.
                child: wrap
                    ? line
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: line,
                      ),
              ),
              SizedBox(width: look.theme.spaceSm),
            ],
          ),
        ),
      ),
    );
  }
}
