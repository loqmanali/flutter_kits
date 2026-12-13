// spec: WOO-7, WOO-3
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/shared/error_text.dart';

/// Runs one user action and shows its failure.
Future<void> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  // Taken before the await: the widget may be gone when the error arrives.
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on WooException catch (error) {
    // An error must not wait behind an older message.
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(errorText(error))));
  }
}
