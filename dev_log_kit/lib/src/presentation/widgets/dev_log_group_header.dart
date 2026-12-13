import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';

/// "Today" or a date, or a minute ("14:03"): what the rows under it share.
class DevLogGroupHeader extends StatelessWidget {
  const DevLogGroupHeader({
    super.key,
    required this.moment,
    required this.isDay,
    required this.now,
  });

  final DateTime moment;
  final bool isDay;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final today =
        moment.year == now.year &&
        moment.month == now.month &&
        moment.day == now.day;
    // Digits are one left-to-right unit in a sentence of either direction.
    final text = isDay && today
        ? context.devStrings.today
        : LogFormat.isolate(
            isDay
                ? LogFormat.stamp(moment).substring(0, 10)
                : LogFormat.time(moment).substring(0, 5),
          );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        look.theme.spaceLg,
        isDay ? look.theme.spaceMd : look.theme.spaceSm,
        look.theme.spaceLg,
        look.theme.spaceXs,
      ),
      child: Semantics(
        header: isDay,
        child: Text(
          text,
          style: isDay
              ? Theme.of(context).textTheme.titleSmall
              : look.meta.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
