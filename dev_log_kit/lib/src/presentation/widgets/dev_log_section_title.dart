import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_icon_button.dart';

/// Title of a block on a detail screen, with an optional copy action.
class DevLogSectionTitle extends StatelessWidget {
  const DevLogSectionTitle(this.title, {super.key, this.onCopy});

  final String title;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        look.theme.spaceXs,
        look.theme.spaceMd,
        0,
        look.theme.spaceXs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          if (onCopy != null)
            DevLogIconButton(
              icon: Icons.copy_rounded,
              label: context.devStrings.copy,
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}
