import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// One choice in a sheet: its word, an optional second line, and a check
/// mark when it is the current one. At least 48 dp high.
class DevLogOptionTile extends StatelessWidget {
  const DevLogOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.leading,
  });

  final String label;
  final String? detail;

  /// Drawn before the word (a colour swatch).
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Semantics(
      button: true,
      selected: selected,
      label: detail == null ? label : '$label, $detail',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: look.theme.minTap),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              look.theme.spaceLg,
              look.theme.spaceSm,
              look.theme.spaceLg,
              look.theme.spaceSm,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  SizedBox(width: look.theme.spaceMd),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: Theme.of(context).textTheme.bodyLarge),
                      if (detail != null) Text(detail!, style: look.meta),
                    ],
                  ),
                ),
                SizedBox(width: look.theme.spaceMd),
                SizedBox.square(
                  dimension: 24,
                  child: selected
                      ? Icon(Icons.check_rounded, color: look.scheme.primary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
