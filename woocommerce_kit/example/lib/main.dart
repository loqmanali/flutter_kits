// spec: WOO-7
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit_example/start_screen.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, this.overrides = const []});

  /// Tests replace the HTTP adapter here.
  final List<Object> overrides;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: overrides.cast(),
    // Riverpod 3 retries a failed provider by itself; here the error is shown
    // and the user decides.
    retry: (_, _) => null,
    child: const MaterialApp(title: 'woocommerce_kit', home: StartScreen()),
  );
}
