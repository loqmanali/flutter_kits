import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_switch.dart';

/// The one switch that shows credentials in full, for this session only.
class DevLogRevealSwitch extends StatelessWidget {
  const DevLogRevealSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    final reveal = context.devLog.revealSecrets;
    return ValueListenableBuilder<bool>(
      valueListenable: reveal,
      builder: (context, on, _) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: look.theme.minTap),
        child: MergeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(look.theme.radiusSm),
            onTap: () => reveal.value = !on,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      0,
                      look.theme.spaceXs,
                      look.theme.spaceMd,
                      look.theme.spaceXs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.revealSecrets, style: look.label),
                        Text(s.revealNote, style: look.meta),
                      ],
                    ),
                  ),
                ),
                DevLogSwitch(value: on, onChanged: (v) => reveal.value = v),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
