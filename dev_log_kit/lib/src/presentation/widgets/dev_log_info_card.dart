import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A white card with a light accent edge, for the facts of one thing.
class DevLogInfoCard extends StatelessWidget {
  const DevLogInfoCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Container(
      padding: EdgeInsets.all(look.theme.spaceMd),
      decoration: BoxDecoration(
        color: look.scheme.surface,
        border: Border.all(color: look.scheme.primary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(look.theme.radiusMd),
      ),
      child: child,
    );
  }
}
