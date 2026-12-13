import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_kit/widget_kit.dart';

/// Not pumpAndSettle: the progress bar animates for the toast's whole life.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('showSnackBar draws its action, and the action runs and closes', (
    tester,
  ) async {
    var undone = 0;
    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => UIHelper.showSnackBar(
                  context,
                  message: 'Removed',
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => undone++,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await frames(tester);
    expect(find.text('Removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await frames(tester);
    expect(undone, 1);
    expect(find.text('Removed'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
