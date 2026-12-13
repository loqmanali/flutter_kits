import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_info_card.dart';
import 'dev_log_ltr_text.dart';
import 'dev_log_reveal_builder.dart';
import 'dev_log_reveal_switch.dart';

/// Which build and which backend this log belongs to, what it masks, and the
/// switch that shows it all.
class DevLogSessionCard extends StatelessWidget {
  const DevLogSessionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final info = context.devLog.session;
    final build = info.build.isEmpty ? '' : ' (${info.build})';
    final gap = SizedBox(height: look.theme.spaceXs);
    return DevLogInfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${info.appName} ${info.version}$build · ${info.platform}',
            style: look.label,
          ),
          gap,
          DevLogRevealBuilder(
            builder: (context, c) =>
                DevLogLtrText(c.backendUrl, style: look.mono),
          ),
          for (final note in info.notes) ...[gap, Text(note, style: look.meta)],
          gap,
          Text(context.devStrings.redactionNote, style: look.meta),
          const DevLogRevealSwitch(),
        ],
      ),
    );
  }
}
