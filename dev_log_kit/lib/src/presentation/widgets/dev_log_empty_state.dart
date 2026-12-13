import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// Nothing to list: the mark of the thing that is absent, a title, a line.
class DevLogEmptyState extends StatelessWidget {
  const DevLogEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final text = Theme.of(context).textTheme;
    // Scrolls, so large text on a short screen never overflows.
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(look.theme.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: look.scheme.onSurfaceVariant),
            SizedBox(height: look.theme.spaceMd),
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            SizedBox(height: look.theme.spaceXs),
            Text(
              body,
              style: text.bodyMedium?.copyWith(
                color: look.scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
