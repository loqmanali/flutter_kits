import 'package:connectivity_kit/connectivity_kit.dart';
import 'package:connectivity_kit/widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ConnectivityKitExampleApp());

class ConnectivityKitExampleApp extends StatefulWidget {
  const ConnectivityKitExampleApp({super.key});

  @override
  State<ConnectivityKitExampleApp> createState() => _ExampleState();
}

class _ExampleState extends State<ConnectivityKitExampleApp> {
  // Fake API URL: the example shows `serverUnreachable` while online.
  late final _kit = ConnectivityKit(
    apiHealthUrl: Uri.parse('https://api.example.invalid/health'),
    fallbackUrls: ConnectivityKit.defaultPublicFallbacks,
  )..start();

  @override
  void dispose() {
    _kit.dispose(); // we created it, we dispose it
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('connectivity_kit')),
        body: Column(
          children: [
            OfflineBanner(kit: _kit, message: 'You are offline'),
            Expanded(
              child: Center(
                child: ConnectivityBuilder(
                  kit: _kit,
                  builder: (context, s) =>
                      Text('${s.state.name} / ${s.reason.name}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
