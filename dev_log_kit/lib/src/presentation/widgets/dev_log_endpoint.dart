import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// The method in its pill and the path beside it, left to right in every
/// language. A long path wraps; nothing is cut.
class DevLogEndpoint extends StatelessWidget {
  const DevLogEndpoint({super.key, required this.method, required this.path});

  final String method;
  final String path;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: look.scheme.primary,
            borderRadius: BorderRadius.circular(theme.radiusSm),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              theme.spaceSm,
              2,
              theme.spaceSm,
              2,
            ),
            child: Text(
              method,
              textDirection: TextDirection.ltr,
              style: look.label.copyWith(
                fontSize: 13,
                color: look.scheme.onPrimary,
              ),
            ),
          ),
        ),
        SizedBox(width: theme.spaceSm),
        Expanded(
          child: Text(
            path,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            style: look.monoBold.copyWith(fontSize: 15),
          ),
        ),
      ],
    );
  }
}
