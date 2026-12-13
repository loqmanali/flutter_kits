import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A bordered white card: a row of the list, a group of settings.
class DevLogCard extends StatelessWidget {
  const DevLogCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Material(
      color: look.scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(look.theme.radiusMd),
        side: BorderSide(color: look.scheme.outlineVariant),
      ),
      child: child,
    );
  }
}
