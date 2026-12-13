# photo_kit

A drop-in photo picker field: a capped grid of thumbnails, a camera/gallery
sheet, a swipeable full-screen preview, and an undo bar with a countdown.
No state-management dependency.

```dart
ValueListenableBuilder<List<String>>(
  valueListenable: photos, // any state holder works
  builder: (context, paths, _) => PhotoPickerField(
    paths: paths,
    onChanged: (next) => photos.value = next,
    maxPhotos: 5,
    title: 'Add photo',
    subtitle: 'Optional. Up to 5 pictures.',
  ),
)
```

A runnable version is in [`example/`](example/lib/main.dart).

Three things it is deliberately strict about:

**It owns no list.** `paths` in, `onChanged` out. The undo reads the list as
it is when the button is tapped, not when the bar appeared, so a photo added in
between survives.

**It owns no palette.** Colours resolve against the host's `ColorScheme`:
`secondary` for accents, `error` for the remove badge, `outlineVariant` for
outlines, `inverseSurface` for the undo bar. Override one at a time through
`PhotoPickerConfig` when the app's tokens and its scheme disagree.

**It owns no copy.** Every word is in `PhotoPickerLabels`; the English defaults
exist so the widget runs out of the box, and a localised app passes its own.

## Native setup

### iOS

Add to `ios/Runner/Info.plist`, with your own wording (in every language the app
ships):

```xml
<key>NSCameraUsageDescription</key>
<string>Explain why the app takes photos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Explain why the app reads photos.</string>
```

Without them iOS ends the app when the camera or library is opened. The kit
picks still images only, so no microphone string is needed.

### Android

Nothing to configure: the system camera and photo picker need no permission in
your manifest. If your manifest **does** declare `android.permission.CAMERA`
(for another feature), Android then requires it to be granted at runtime, or
"Take a photo" fails with `pickFailed`.

Android may destroy the activity while the camera or gallery is open on a
low-memory device. The kit does **not** recover that pick; an app that must
should call `ImagePicker().retrieveLostData()` at startup (see the
[`image_picker` README](https://pub.dev/packages/image_picker)).

## What it already knows

- `pickMultiImage(limit:)` **throws below 2**, so the last free slot goes
  through `pickImage` instead.
- `limit` is advisory: Android's "only selected photos" picker ignores it. The
  extra photos are trimmed *and the person is told*, rather than vanishing.
- `SnackBar.persist` defaults to `action != null`, so an undo bar with an
  action never dismisses itself unless you say `persist: false`.
- Material starts a snackbar's dismiss timer only *after* its 250 ms entrance,
  so the countdown ring has to run that much longer or it sits on zero.
- The picker **throws** when camera or photo access was refused (iOS never
  asks twice), so the tap says `PhotoPickerLabels.pickFailed` instead of doing
  nothing. Picks are also downscaled to 2048px / quality 85 before they reach
  `onChanged`, because a phone original is several MB to upload.

Paths are files on the device (`dart:io`); the web is not supported. The picked
files live in the app's cache: copy any you need to keep.

## Tests

`flutter test`. The picker is faked by assigning `ImagePickerPlatform.instance`,
so no OS dialog is involved.
