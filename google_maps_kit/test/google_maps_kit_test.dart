import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    show CameraUpdateNewLatLng;
import 'package:google_maps_kit/google_maps_kit.dart';

// Not covered: the native GoogleMap platform view does not render under
// flutter_test, so real camera gestures, tap-to-animate and rendering need a
// device. The idle rule is tested by calling the GoogleMap callbacks directly. These tests cover the Dart-side
// wiring that is visible in the widget tree.
const _start = LatLng(51.4779, -0.0015);

void main() {
  testWidgets('MapCenterPicker passes parameters and overlays the pin', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: MapCenterPicker(
          initialTarget: _start,
          initialZoom: 13,
          style: '[]',
          myLocationEnabled: true,
          pin: SizedBox(key: Key('pin'), width: 10, height: 10),
        ),
      ),
    );

    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    expect(map.initialCameraPosition.target, _start);
    expect(map.initialCameraPosition.zoom, 13);
    expect(map.style, '[]');
    expect(map.myLocationEnabled, isTrue);
    expect(map.onCameraIdle, isNotNull);

    // Pin is centred on the map and ignores pointers.
    expect(
      tester.getCenter(find.byKey(const Key('pin'))),
      tester.getCenter(find.byType(GoogleMap)),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('pin')),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });

  testWidgets('padding goes to the map and the pin follows the target', (
    tester,
  ) async {
    const padding = EdgeInsets.only(top: 100, bottom: 300);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MapCenterPicker(
          initialTarget: _start,
          padding: padding,
          pin: SizedBox(key: Key('pin'), width: 10, height: 10),
        ),
      ),
    );
    expect(tester.widget<GoogleMap>(find.byType(GoogleMap)).padding, padding);
    final map = tester.getRect(find.byType(GoogleMap));
    // Centre of the uncovered region, not of the whole map.
    expect(
      tester.getCenter(find.byKey(const Key('pin'))).dy,
      map.top + 100 + (map.height - 400) / 2,
    );
  });

  testWidgets('MapCenterPicker draws the default pin', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MapCenterPicker(initialTarget: _start),
      ),
    );
    expect(find.byType(DefaultMapPin), findsOneWidget);
  });

  testWidgets('StaticMapPreview is non-interactive with one marker', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: StaticMapPreview(target: _start),
      ),
    );

    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    expect(map.markers.single.position, _start);
    expect(map.scrollGesturesEnabled, isFalse);
    expect(map.zoomGesturesEnabled, isFalse);
    expect(map.rotateGesturesEnabled, isFalse);
    expect(map.tiltGesturesEnabled, isFalse);
    expect(map.mapToolbarEnabled, isFalse);
    expect(map.zoomControlsEnabled, isFalse);
    expect(map.liteModeEnabled, isTrue); // flutter_test defaults to Android
  });

  testWidgets('StaticMapPreview is not lite on iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: StaticMapPreview(target: _start),
      ),
    );
    expect(
      tester.widget<GoogleMap>(find.byType(GoogleMap)).liteModeEnabled,
      isFalse,
    );
  });

  testWidgets('onCenterChanged fires on idle after a move only', (
    tester,
  ) async {
    final centres = <LatLng>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MapCenterPicker(
          initialTarget: _start,
          onCenterChanged: centres.add,
        ),
      ),
    );
    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));

    map.onCameraIdle!(); // initial idle: nothing moved
    expect(centres, isEmpty);

    const moved = LatLng(48.8584, 2.2945);
    map.onCameraMoveStarted!();
    map.onCameraMove!(const CameraPosition(target: moved, zoom: 13));
    expect(centres, isEmpty); // not per move
    map.onCameraIdle!();
    expect(centres, [moved]);

    map.onCameraIdle!(); // idle again with no new move
    expect(centres, [moved]);
  });

  testWidgets(
    'a move asked for before the map exists is applied once it does',
    (tester) async {
      final controller = MapCenterPickerController();
      await controller.animateTo(const LatLng(1, 1));
      await controller.jumpTo(const LatLng(2, 2)); // only the latest is kept
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MapCenterPicker(initialTarget: _start, controller: controller),
        ),
      );
      final map = _FakeMapController();
      tester.widget<GoogleMap>(find.byType(GoogleMap)).onMapCreated!(map);

      expect(map.moves, hasLength(1));
      expect(
        (map.moves.single as CameraUpdateNewLatLng).latLng,
        const LatLng(2, 2),
      );
    },
  );

  test('animateTo before the map exists does not throw', () async {
    await MapCenterPickerController().animateTo(_start, zoom: 14);
  });

  test('warmUpGoogleMaps is a no-op off Android and idempotent', () async {
    // The default platform instance in flutter_test is not the Android one.
    final first = warmUpGoogleMaps();
    expect(identical(first, warmUpGoogleMaps()), isTrue);
    await first;
  });
}

class _FakeMapController implements GoogleMapController {
  final List<CameraUpdate> moves = [];

  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate) async =>
      moves.add(cameraUpdate);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
