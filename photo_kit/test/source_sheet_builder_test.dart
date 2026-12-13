import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_kit/photo_kit.dart';

/// The opt-in hook: a host can draw the camera-or-gallery sheet itself, and
/// the kit's own sheet is what is shown when it does not.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    PhotoPickerConfig config = const PhotoPickerConfig(),
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhotoPickerField(
            paths: const [],
            onChanged: (_) {},
            maxPhotos: 5,
            title: 'Add photo',
            config: config,
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
  }

  testWidgets('the default is the kit sheet', (tester) async {
    await pump(tester);
    expect(find.text('Take a photo'), findsOneWidget);
  });

  testWidgets("a host's builder replaces the sheet's content", (tester) async {
    await pump(
      tester,
      config: PhotoPickerConfig(
        sourceSheetBuilder: (context, onCamera, onGallery) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('host sheet'),
            TextButton(onPressed: onGallery, child: const Text('host gallery')),
          ],
        ),
      ),
    );
    expect(find.text('host sheet'), findsOneWidget);
    expect(find.text('Take a photo'), findsNothing);
  });
}
