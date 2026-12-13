# google_maps_kit

A small layer over `google_maps_flutter`: a centre-pin location picker, a
static preview and a renderer warm-up. No app imports, no state management, no
geocoding, no theming: everything comes in through constructor parameters.

A runnable app is in [`example/`](example/lib/main.dart).

## Native setup

`google_maps_flutter` 2.20 needs **iOS 15+** and **Android minSdk 24+**. In
Google Cloud, enable "Maps SDK for Android" and "Maps SDK for iOS" for your key;
without that the map renders grey and the log says "Authorization failure".
Restrict each key to your app (package name and signing SHA-1, or bundle id) and
keep it out of git. `YOUR_..._MAPS_API_KEY` below is a placeholder.

### Android

In `android/app/src/main/AndroidManifest.xml`, inside `<application>`:

```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="${GOOGLE_MAPS_API_KEY}"/>
```

Supply it from `android/app/build.gradle.kts`, reading a value that is not
committed (`local.properties`, or an environment variable in CI):

```kotlin
defaultConfig {
    manifestPlaceholders["GOOGLE_MAPS_API_KEY"] =
        System.getenv("GOOGLE_MAPS_API_KEY") ?: "YOUR_ANDROID_MAPS_API_KEY"
}
```

### iOS

In `ios/Runner/AppDelegate.swift`, before the plugins are registered:

```swift
import GoogleMaps
// ...
GMSServices.provideAPIKey("YOUR_IOS_MAPS_API_KEY")
```

Do not commit the real key: read it from `Info.plist`, filled by a build setting
from an ignored `.xcconfig`. Set `platform :ios, '15.0'` in the `Podfile`.

### Location (only with `myLocationEnabled: true`)

The kit does not ask for permission. Declare it, and request it at runtime (for
example with `permission_handler` or `geolocator`) before turning the flag on.

`ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Explain why the app shows your location.</string>
```

`AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

## MapCenterPicker

The map pans under a fixed pin. `onCenterChanged` fires when the camera goes
idle after a move, never per frame and never for the initial position. Tapping
the map recentres on the tapped point. The pin is centred exactly on the map
centre; a teardrop pin should shift itself up by half its height.

```dart
final controller = MapCenterPickerController();

MapCenterPicker(
  initialTarget: const LatLng(51.4779, -0.0015),
  initialZoom: 13,
  controller: controller, // keep the same instance
  onCameraMoveStarted: () => dragging.value = true,
  onCenterChanged: (centre) => reverseGeocode(centre),
  pin: const DefaultMapPin(), // or any widget
  padding: const EdgeInsets.only(bottom: 240), // what your UI covers
  style: null, // optional map style JSON
);

controller.animateTo(const LatLng(48.8584, 2.2945), zoom: 14);
controller.jumpTo(const LatLng(48.8584, 2.2945)); // no animation, for long hops
```

`onCameraMoveStarted` fires for programmatic animations too (the Google API
does not say whether a gesture caused it); `onCenterChanged` follows either way.
A move requested before the map exists is applied once it does.

## StaticMapPreview

```dart
const StaticMapPreview(target: LatLng(51.4779, -0.0015), zoom: 15);
```

Gestures, zoom controls and the toolbar are off; `liteModeEnabled` is on for
Android. The camera is placed once: give the widget a `ValueKey(target)` if the
target can change while it is on screen.

## Warm-up

The first map on Android loads the renderer from Play services, which can take
seconds on a slow device. Call this once, after your first frame and without
awaiting it:

```dart
unawaited(warmUpGoogleMaps());
```

It is a no-op off Android, idempotent, and swallows its own errors.

## Tests

`flutter test`. The native map does not render under `flutter_test`: the tests
check the parameters handed to `GoogleMap`, the pin overlay, and the callbacks.
Real camera events, tap animation and rendering need a device.
