import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// Copies text and says so.
abstract final class DevLogClipboard {
  /// Puts [text] on the clipboard and shows [message] (default "Copied").
  static Future<void> copy(
    BuildContext context,
    String text, {
    String? message,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final said = message ?? context.devStrings.copied;
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(said)));
  }
}
