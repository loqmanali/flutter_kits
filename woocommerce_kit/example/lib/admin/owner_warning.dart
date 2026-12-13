// spec: WOO-7, WOO-2
import 'package:material_ui/material_ui.dart';

class OwnerWarning extends StatelessWidget {
  const OwnerWarning({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.all(12),
      child: Text(
        'For the store owner’s app only. These keys can read and change the '
        'whole store: never ship this screen in an app for shoppers.',
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }
}
