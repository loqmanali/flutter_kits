import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_kit/photo_kit.dart';

/// Pins what the preview and the field's parts do on screen: a zoomed photo
/// keeps its drags, a page left behind is un-zoomed, a long set is counted in
/// words, and a disabled field stops answering.
void main() {
  List<String> photos(int n) => [
    for (var i = 0; i < n; i++) '/tmp/photo$i.jpg',
  ];

  Future<void> pumpField(
    WidgetTester tester,
    List<String> paths, {
    bool enabled = true,
    ValueChanged<List<String>>? onChanged,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhotoPickerField(
            paths: paths,
            onChanged: onChanged ?? (_) {},
            maxPhotos: 20,
            enabled: enabled,
            title: 'Add photo',
            subtitle: 'Optional.',
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester, int index) async {
    await tester.tap(find.bySemanticsLabel('View photo').at(index));
    await tester.pumpAndSettle();
  }

  PageView pageView(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView));

  InteractiveViewer viewer(WidgetTester tester) =>
      tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));

  Future<void> zoom(WidgetTester tester, double scale) async {
    final current = viewer(tester);
    current.transformationController!.value = Matrix4.diagonal3Values(
      scale,
      scale,
      1,
    );
    current.onInteractionEnd!(ScaleEndDetails());
    await tester.pump();
  }

  testWidgets('a zoomed photo keeps its drags until it is zoomed out', (
    tester,
  ) async {
    await pumpField(tester, photos(3));
    await open(tester, 0);
    expect(pageView(tester).physics, isA<PageScrollPhysics>());

    await zoom(tester, 2);
    expect(pageView(tester).physics, isA<NeverScrollableScrollPhysics>());

    await zoom(tester, 1);
    expect(pageView(tester).physics, isA<PageScrollPhysics>());
  });

  testWidgets('leaving a zoomed photo resets it and frees the pages', (
    tester,
  ) async {
    await pumpField(tester, photos(3));
    await open(tester, 0);
    final first = viewer(tester).transformationController!;
    await zoom(tester, 2);

    pageView(tester).controller!.jumpToPage(1);
    await tester.pumpAndSettle();

    expect(first.value, Matrix4.identity());
    expect(pageView(tester).physics, isA<PageScrollPhysics>());
  });

  testWidgets('a long set is counted, and the count follows the page', (
    tester,
  ) async {
    await pumpField(tester, photos(12));
    await open(tester, 2);
    expect(find.text('3 / 12'), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNothing);

    pageView(tester).controller!.jumpToPage(4);
    await tester.pumpAndSettle();
    expect(find.text('5 / 12'), findsOneWidget);
  });

  testWidgets('the close button ends the preview', (tester) async {
    await pumpField(tester, photos(2));
    await open(tester, 0);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('a disabled field neither removes nor adds', (tester) async {
    final changes = <List<String>>[];
    await pumpField(tester, photos(2), enabled: false, onChanged: changes.add);
    expect(find.text('Optional.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Remove photo').first);
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();

    expect(changes, isEmpty);
    expect(find.text('Take a photo'), findsNothing);
  });

  testWidgets('a right-to-left field keeps the count left-to-right', (
    tester,
  ) async {
    await pumpField(tester, photos(2));
    expect(
      tester.widget<Text>(find.text('2/20')).textDirection,
      TextDirection.ltr,
    );
  });
}
