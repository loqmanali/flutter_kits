import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';

/// Rebuilds [builder] whenever the reveal switch moves. Every text that came
/// out of an entry is read inside it, through `controller.shown`.
class DevLogRevealBuilder extends StatelessWidget {
  const DevLogRevealBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, DevLogController controller)
  builder;

  @override
  Widget build(BuildContext context) {
    final controller = context.devLog;
    return ValueListenableBuilder<bool>(
      valueListenable: controller.revealSecrets,
      builder: (context, _, _) => builder(context, controller),
    );
  }
}
