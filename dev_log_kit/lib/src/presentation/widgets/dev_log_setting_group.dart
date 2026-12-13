import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_card.dart';

/// A heading over a card of setting rows.
class DevLogSettingGroup extends StatelessWidget {
  const DevLogSettingGroup({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            theme.spaceXs,
            theme.spaceMd,
            theme.spaceXs,
            theme.spaceXs,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        DevLogCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, color: look.scheme.outlineVariant),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
