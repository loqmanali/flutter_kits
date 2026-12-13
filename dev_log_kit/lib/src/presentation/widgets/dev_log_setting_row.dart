import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_switch.dart';

/// One setting: its name, then a switch, or the current value that opens a
/// sheet. The whole row is the target.
class DevLogSettingRow extends StatelessWidget {
  const DevLogSettingRow.toggle({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
  }) : value = null;

  const DevLogSettingRow.choice({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  }) : on = null;

  final String label;
  final bool? on;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final text = Theme.of(context).textTheme.bodyLarge;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.minTap + theme.spaceSm),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              theme.spaceMd,
              theme.spaceXs,
              theme.spaceMd,
              theme.spaceXs,
            ),
            child: Row(
              children: [
                Expanded(child: Text(label, style: text)),
                SizedBox(width: theme.spaceSm),
                if (on != null)
                  DevLogSwitch(value: on!, onChanged: (_) => onTap())
                else ...[
                  // Not flexible: the label takes all the free width and the
                  // value ends the row, where the switches are.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                    ),
                    child: Text(
                      value!,
                      style: text?.copyWith(
                        color: look.scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.keyboard_arrow_left_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: look.scheme.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
