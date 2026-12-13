import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../theme/dev_log_tone_kind.dart';

/// A short word on the tint of its class.
class DevLogPill extends StatelessWidget {
  const DevLogPill(this.text, {super.key, required this.kind});

  final String text;
  final DevLogToneKind kind;

  static final _arabic = RegExp('[؀-ۿ]');

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final tone = look.tone(kind);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(look.theme.radiusSm),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          look.theme.spaceSm,
          2,
          look.theme.spaceSm,
          2,
        ),
        child: Text(
          text,
          // The pill sits in a left-to-right line; Arabic words keep their
          // own direction.
          textDirection: _arabic.hasMatch(text)
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: look.label.copyWith(fontSize: 13, color: tone.foreground),
        ),
      ),
    );
  }
}
