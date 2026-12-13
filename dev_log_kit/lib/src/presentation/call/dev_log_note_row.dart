import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A line of a dark block that is not the body itself.
class DevLogNoteRow extends StatelessWidget {
  const DevLogNoteRow(
    this.text, {
    super.key,
    required this.code,
    required this.textSize,
  });

  final String text;

  /// Technical text: left to right, monospace.
  final bool code;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spaceMd,
        theme.spaceSm,
        theme.spaceMd,
        theme.spaceSm,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textDirection: code ? TextDirection.ltr : null,
          textAlign: code ? TextAlign.left : TextAlign.start,
          style: (code ? look.mono : look.meta).copyWith(
            fontSize: textSize,
            color: context.devCode.punctuation,
          ),
        ),
      ),
    );
  }
}
