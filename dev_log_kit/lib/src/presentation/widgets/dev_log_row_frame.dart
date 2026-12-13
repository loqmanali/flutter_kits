import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_card.dart';

/// A row of the list: a card that opens the entry. Its second line is the
/// [facts] and the clock; the clock stays on the last line of the facts
/// instead of dropping to a line of its own.
class DevLogRowFrame extends StatelessWidget {
  const DevLogRowFrame({
    super.key,
    required this.title,
    required this.facts,
    required this.at,
    required this.onOpen,
    required this.label,
  });

  final Widget title;
  final List<Widget> facts;

  /// `14:03:22`
  final String at;
  final VoidCallback onOpen;

  /// What a screen reader says about the row.
  final String label;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spaceSm,
        0,
        theme.spaceSm,
        theme.spaceSm,
      ),
      child: DevLogCard(
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          onTap: onOpen,
          child: InkWell(
            onTap: onOpen,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: theme.minTap),
              child: Padding(
                padding: EdgeInsets.all(theme.spaceSm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title,
                    SizedBox(height: theme.spaceXs),
                    Row(
                      textDirection: TextDirection.ltr,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Wrap(
                            textDirection: TextDirection.ltr,
                            spacing: theme.spaceSm,
                            runSpacing: theme.spaceXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: facts,
                          ),
                        ),
                        SizedBox(width: theme.spaceSm),
                        Text(
                          at,
                          textDirection: TextDirection.ltr,
                          style: look.meta.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
