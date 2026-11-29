import 'package:connectivity_kit/connectivity_kit.dart';
import 'package:connectivity_kit/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('OfflineBanner shows only after the delay and hides on online', (
    tester,
  ) async {
    final radio = FakeRadio(up: false);
    final prober = FakeProber()..codes['api.test'] = 200;
    final kit = ConnectivityKit(
      apiHealthUrl: Uri.parse('https://api.test/health'),
      radio: radio,
      prober: prober,
      observeLifecycle: false,
    );
    addTearDown(kit.dispose);
    await kit.start();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              OfflineBanner(kit: kit, message: 'No connection'),
              ConnectivityBuilder(
                kit: kit,
                builder: (_, s) => Text(s.state.name),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('offline'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('No connection'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No connection'), findsOneWidget);

    radio.emit(true);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No connection'), findsNothing);
    expect(find.text('online'), findsOneWidget);
  });
}
