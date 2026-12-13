import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_ltr_text.dart';

/// A block of technical text on the plain surface. A long text is drawn as
/// several of these in a row (`DevLogTextChunks`), so only the [last] one
/// closes the block with a divider.
class DevLogCodePanel extends StatelessWidget {
  const DevLogCodePanel(this.text, {super.key, this.last = true});

  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            look.theme.spaceXs,
            0,
            look.theme.spaceXs,
            0,
          ),
          child: DevLogLtrText(
            text,
            block: true,
            style: look.mono.copyWith(
              fontSize: context.devLog.settings.value.textSize.toDouble(),
            ),
          ),
        ),
        if (last)
          Divider(
            height: look.theme.spaceXl,
            color: look.scheme.outlineVariant,
          ),
      ],
    );
  }
}
