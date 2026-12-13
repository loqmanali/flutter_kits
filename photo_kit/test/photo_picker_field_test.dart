import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_kit/photo_kit.dart';

/// What the field promises: the cap is *visible* before it bites, the control
/// that removes a photo is big enough to hit, a photo removed by accident
/// comes back, and the OS picker is never asked for more than there is room
/// for — nor trusted to obey when it is.
void main() {
  List<String> photos(int n) => [
    for (var i = 0; i < n; i++) '/tmp/photo$i.jpg',
  ];

  /// Holds the list across rebuilds, the way a host app's state would: undo is
  /// only meaningful against live state.
  Future<ValueNotifier<List<String>>> pump(
    WidgetTester tester,
    List<String> initial, {
    int maxPhotos = 5,
  }) async {
    final paths = ValueNotifier<List<String>>(initial);
    addTearDown(paths.dispose);

    // The default 800×600 surface puts a bottom-aligned snackbar half
    // off-screen, where nothing is hit-testable.
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<List<String>>(
            valueListenable: paths,
            builder: (_, list, _) => PhotoPickerField(
              paths: list,
              onChanged: (next) => paths.value = next,
              maxPhotos: maxPhotos,
              title: 'Add photo',
            ),
          ),
        ),
      ),
    );
    return paths;
  }

  /// The snackbar slides in, and Material arms its dismiss timer on the first
  /// build after that; it is not tappable on the frame it is asked for. Not
  /// `pumpAndSettle`: that would run the countdown out and take the bar away.
  Future<void> settleSnackBar(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 16));
  }

  /// A snackbar left on screen holds a timer the binding refuses to end on.
  Future<void> clearSnackBar(WidgetTester tester) async {
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .clearSnackBars();
    await tester.pumpAndSettle();
  }

  testWidgets('the count appears once there is something to count', (
    tester,
  ) async {
    await pump(tester, const []);
    expect(find.textContaining('/5'), findsNothing);

    await pump(tester, photos(2));
    expect(find.text('2/5'), findsOneWidget);
  });

  testWidgets('the add tile is gone at the cap, and the count says why', (
    tester,
  ) async {
    await pump(tester, photos(4));
    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);

    await pump(tester, photos(5));
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('the cap is the host\'s, not five', (tester) async {
    await pump(tester, photos(3), maxPhotos: 3);

    expect(find.text('3/3'), findsOneWidget);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
  });

  testWidgets('remove takes the photo out, from its own corner', (
    tester,
  ) async {
    final paths = await pump(tester, photos(3));

    final remove = find.bySemanticsLabel('Remove photo');
    expect(remove, findsNWidgets(3));
    // The tap area is padding around a 22pt mark, not the mark itself — and
    // not so large that it reaches the middle of the tile, where a tap means
    // "open this photo". Both bounds matter.
    final size = tester.getSize(remove.first);
    expect(size.width, greaterThanOrEqualTo(32));
    expect(size.width, lessThan(40));
    expect(size.height, size.width);

    await tester.tap(remove.first);
    await settleSnackBar(tester);

    expect(paths.value, ['/tmp/photo1.jpg', '/tmp/photo2.jpg']);
    // The bar says how long the undo lasts, counting down from five.
    expect(find.text('5'), findsOneWidget);
    await clearSnackBar(tester);
  });

  testWidgets('the countdown still has time left when the bar leaves', (
    tester,
  ) async {
    // It used to run out half a second early and sit on zero: Material starts
    // the dismiss timer only once the bar has finished sliding in. And with an
    // action attached the bar used to never leave at all — `SnackBar.persist`
    // defaults to `action != null`.
    await pump(tester, photos(2));
    await tester.tap(find.bySemanticsLabel('Remove photo').first);
    await settleSnackBar(tester);

    await tester.pump(const Duration(milliseconds: 4500));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('0'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('undo puts the photo back where it was', (tester) async {
    final paths = await pump(tester, photos(3));

    // The middle one, so a restore at the end would show up as a failure.
    await tester.tap(find.bySemanticsLabel('Remove photo').at(1));
    await settleSnackBar(tester);
    expect(paths.value, ['/tmp/photo0.jpg', '/tmp/photo2.jpg']);

    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(paths.value, photos(3));
    await clearSnackBar(tester);
  });

  testWidgets('undo keeps a photo added while the bar was up', (tester) async {
    final paths = await pump(tester, photos(2));

    await tester.tap(find.bySemanticsLabel('Remove photo').first);
    await settleSnackBar(tester);

    // A pick that finished before the bar timed out. The undo was armed before
    // this existed; dropping it here would be silent data loss.
    paths.value = [...paths.value, '/tmp/late.jpg'];
    await tester.pump();

    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(paths.value, [
      '/tmp/photo0.jpg',
      '/tmp/photo1.jpg',
      '/tmp/late.jpg',
    ]);
    await clearSnackBar(tester);
  });

  group('preview', () {
    Future<PageController> openFrom(WidgetTester tester, int index) async {
      await tester.tap(find.bySemanticsLabel('View photo').at(index));
      await tester.pumpAndSettle();
      return tester.widget<PageView>(find.byType(PageView)).controller!;
    }

    testWidgets('opens on the photo that was tapped, not the first one', (
      tester,
    ) async {
      await pump(tester, photos(4));

      final pages = await openFrom(tester, 2);
      expect(pages.page, 2);
    });

    testWidgets('swipes through the whole set', (tester) async {
      // The point of the gallery: comparing two shots should not mean
      // closing and reopening the preview.
      await pump(tester, photos(3));
      final pages = await openFrom(tester, 0);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(pages.page, 1);
    });

    testWidgets('one photo gets no indicator', (tester) async {
      await pump(tester, photos(1));
      await openFrom(tester, 0);

      // Dots that can only ever say "1 of 1" are decoration.
      expect(find.byType(AnimatedContainer), findsNothing);
    });

    testWidgets('the wide dot follows the page, from the first frame', (
      tester,
    ) async {
      await pump(tester, photos(3));
      await openFrom(tester, 1);

      final dots = tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(dots.map((d) => (d.constraints?.maxWidth ?? 0) > 10).toList(), [
        false,
        true,
        false,
      ]);
    });

    testWidgets('a set has a dot each, and the current one is wider', (
      tester,
    ) async {
      await pump(tester, photos(3));
      await openFrom(tester, 0);

      final dots = tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(dots.length, 3);
      expect(dots.map((d) => (d.constraints?.maxWidth ?? 0) > 10).toList(), [
        true,
        false,
        false,
      ]);
    });
  });

  group('picking against the cap', () {
    late _FakePicker picker;

    setUp(() {
      picker = _FakePicker();
      ImagePickerPlatform.instance = picker;
    });

    Future<void> openGallery(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks the gallery for only the slots that are left', (
      tester,
    ) async {
      await pump(tester, photos(3));
      await openGallery(tester);

      expect(picker.multiLimit, 2);
      // Downscaled on the way in: a phone original is several MB to upload.
      expect(picker.multiOptions?.imageOptions.maxWidth, 2048);
      expect(picker.multiOptions?.imageOptions.imageQuality, 85);
      await clearSnackBar(tester);
    });

    testWidgets('one slot left is a single pick, not a limit of one', (
      tester,
    ) async {
      // `pickMultiImage(limit: 1)` throws — the platform interface refuses
      // anything under two — so the last slot has to go through pickImage.
      await pump(tester, photos(4));
      await openGallery(tester);

      expect(picker.multiCalls, 0);
      expect(picker.singleCalls, 1);
      expect(picker.singleOptions?.maxHeight, 2048);
    });

    testWidgets('a refused camera says so instead of doing nothing', (
      tester,
    ) async {
      // iOS throws once access has been denied; the tap used to end there.
      picker.error = PlatformException(code: 'camera_access_denied');
      final paths = await pump(tester, photos(1));
      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take a photo'));
      await tester.pump();

      expect(paths.value, photos(1));
      expect(
        find.text(
          "Couldn't open the camera or photos. Check the app's access in Settings.",
        ),
        findsOneWidget,
      );
      await clearSnackBar(tester);
    });

    testWidgets('keeps what fits and says the rest did not', (tester) async {
      // Android's "only selected photos" picker ignores the limit and returns
      // everything ticked. Six came back for two free slots.
      picker.returns = 6;
      final paths = await pump(tester, photos(3));
      await openGallery(tester);

      expect(paths.value.length, 5);
      expect(
        find.text('The limit is 5 photos, so only 2 were added.'),
        findsOneWidget,
      );
      await clearSnackBar(tester);
    });
  });
}

/// Stands in for the OS picker: records what it was asked for, hands back as
/// many files as [returns].
class _FakePicker extends ImagePickerPlatform {
  int? multiLimit;
  MultiImagePickerOptions? multiOptions;
  ImagePickerOptions? singleOptions;
  int multiCalls = 0;
  int singleCalls = 0;

  /// Thrown instead of returning, the way a refused permission arrives.
  Exception? error;

  /// How many the OS hands back, which is not always what it was asked for.
  int returns = 1;

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    multiCalls++;
    multiLimit = options.limit;
    multiOptions = options;
    return [for (var i = 0; i < returns; i++) XFile('/tmp/picked$i.jpg')];
  }

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    singleCalls++;
    singleOptions = options;
    if (error case final error?) throw error;
    return XFile('/tmp/picked0.jpg');
  }
}
