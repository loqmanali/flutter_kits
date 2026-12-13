import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A pill sized by its word (no tap-target floor: a chip is a small word in a
/// row of small words). Selected is the primary container, never colour alone:
/// it carries a check and `Semantics(selected:)`.
class DevLogChip extends StatelessWidget {
  const DevLogChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final scheme = look.scheme;
    final theme = look.theme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final glyph = selected ? Icons.check_rounded : icon;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? scheme.primary : scheme.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? scheme.primary : scheme.outline),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              theme.spaceMd,
              theme.spaceSm,
              theme.spaceMd,
              theme.spaceSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (glyph != null) ...[
                  Icon(glyph, size: 16, color: foreground),
                  SizedBox(width: theme.spaceXs),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: look.label.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
