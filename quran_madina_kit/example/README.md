# Madina reader example

The default entry point runs direction A: an Arabic, paper-colored reader with a thin double folio frame. It opens page 3, supports all 604 pages, and uses the kit's real text renderer at rest.

- Drag left to right to advance, right to left to go back. Pull near the top or bottom to change the curl angle. Short/canceled drags return to the original page.
- Previous/next buttons provide a gesture alternative and stop at the first/last page.
- Display options switch the five bundled fonts, light/dark/system appearance, or jump to a page using Arabic or Western digits.
- OS reduced-motion settings replace the page immediately.
- The original page/verse/words/marks technical demo remains available from display options, or at `/technical-demo`.

Run from this folder:

```sh
flutter pub get
flutter run
flutter test
```

For simulator inspection using Flutter Driver extensions, use the development-only entry point:

```sh
flutter run -t test_driver/driver_main.dart
```

The animation is native Flutter canvas geometry. It captures only the current and destination rendered pages during a turn and disposes the temporary images on completion, cancellation, configuration changes or unmount. The HTML/video study remains under the parent package's `design/2026-10-19-madina-reader/` folder.
