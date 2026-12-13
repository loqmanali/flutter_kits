import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// Hands text to the system share sheet, and says so when it cannot.
abstract final class DevLogShare {
  /// The box of [context]'s widget on screen (where a tablet's share sheet
  /// points), or null.
  static Rect? rectOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  /// Shares [text], pointing the sheet at [button].
  static Future<void> text(BuildContext button, String text) async {
    final controller = button.devLog;
    final failed = button.devStrings.shareFailed;
    final messenger = ScaffoldMessenger.maybeOf(button);
    try {
      await controller.sharer.shareText(text, origin: rectOf(button));
    } on Exception {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
