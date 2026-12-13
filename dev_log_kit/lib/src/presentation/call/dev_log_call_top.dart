import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_endpoint.dart';
import '../widgets/dev_log_status_pill.dart';

/// Method and path, then the facts the tester chose. Only what was sent and
/// received.
class DevLogCallTop extends StatelessWidget {
  const DevLogCallTop({
    super.key,
    required this.call,
    required this.controller,
    required this.facts,
  });

  final ApiCall call;
  final DevLogController controller;
  final Set<DevLogCallFact> facts;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final meta = look.meta.copyWith(fontSize: 13);
    final query = call.query.isEmpty ? '' : '?${call.query}';
    final body = call.responseBody;
    String? textOf(DevLogCallFact fact) => switch (fact) {
      DevLogCallFact.status => null,
      DevLogCallFact.duration =>
        call.duration == null ? null : LogFormat.duration(call.duration!),
      DevLogCallFact.size =>
        body == null || body.bytes < 0 ? null : LogFormat.size(body.bytes),
      DevLogCallFact.started => LogFormat.time(call.at),
      DevLogCallFact.url => controller.shown(call, call.url),
      DevLogCallFact.requestId =>
        call.requestId == null
            ? null
            : 'Request ID: ${controller.shown(call, call.requestId!)}',
      DevLogCallFact.number => '#${call.id}',
      DevLogCallFact.operation =>
        call.operation == null ? null : controller.shown(call, call.operation!),
    };

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spaceMd,
        theme.spaceXs,
        theme.spaceMd,
        theme.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DevLogEndpoint(
            method: call.method,
            path: controller.shown(call, '${call.path}$query'),
          ),
          if (facts.isNotEmpty) ...[
            SizedBox(height: theme.spaceSm),
            Wrap(
              textDirection: TextDirection.ltr,
              spacing: theme.spaceMd,
              runSpacing: theme.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final fact in DevLogCallFact.values)
                  if (facts.contains(fact))
                    if (fact == DevLogCallFact.status)
                      DevLogStatusPill(call)
                    else if (textOf(fact) case final text?)
                      Text(text, textDirection: TextDirection.ltr, style: meta),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
