import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../theme/dev_log_code_colors.dart';

/// A small piece of a code palette: its ground with three syntax colours.
class DevLogCodeSwatch extends StatelessWidget {
  const DevLogCodeSwatch(this.colors, {super.key});

  final DevLogCodeColors colors;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.ground,
          border: Border.all(color: colors.edge ?? look.scheme.outlineVariant),
          borderRadius: BorderRadius.circular(look.theme.radiusSm),
        ),
        child: Padding(
          padding: EdgeInsets.all(look.theme.spaceSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: look.theme.spaceXs,
            children: [
              for (final color in [colors.key, colors.string, colors.number])
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(dimension: look.theme.spaceSm),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
