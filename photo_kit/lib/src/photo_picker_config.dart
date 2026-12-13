import 'package:material_ui/material_ui.dart';

/// Every word the picker says, so the kit ships no copy of its own.
///
/// The defaults are English and exist only so the widget can be dropped into a
/// project and run; an app with localisation passes its own strings and never
/// sees them.
@immutable
class PhotoPickerLabels {
  const PhotoPickerLabels({
    this.addPhoto = 'Add photo',
    this.removePhoto = 'Remove photo',
    this.viewPhoto = 'View photo',
    this.takePhoto = 'Take a photo',
    this.chooseFromGallery = 'Choose from gallery',
    this.photoRemoved = 'Photo removed',
    this.undo = 'Undo',
    this.limitTrimmed = _defaultLimitTrimmed,
    this.pickFailed = "Couldn't open the camera or photos. Check the app's access in Settings.",
  });

  /// Names the add tile, and titles the camera/gallery sheet.
  final String addPhoto;
  final String removePhoto;
  final String viewPhoto;
  final String takePhoto;
  final String chooseFromGallery;

  /// The undo bar's message.
  final String photoRemoved;
  final String undo;

  /// Said when the OS hands back more photos than there was room for — a
  /// sentence rather than a string because it names both numbers.
  final String Function(int added, int max) limitTrimmed;

  /// Said when the camera or gallery would not open — most often because the
  /// person turned off access, which the OS does not ask about twice.
  final String pickFailed;

  static String _defaultLimitTrimmed(int added, int max) =>
      'The limit is $max photos, so only $added were added.';
}

/// Sizes, colours and timings.
///
/// Every colour is nullable and resolves against the host app's [ColorScheme],
/// so the widget lands in a new project already wearing its theme. Set one
/// only to override that.
@immutable
class PhotoPickerConfig {
  const PhotoPickerConfig({
    this.tileSize = 80,
    this.tileRadius = 12,
    this.spacing = 10,
    this.undoWindow = const Duration(seconds: 5),
    this.accentColor,
    this.removeColor,
    this.onRemoveColor,
    this.borderColor,
    this.placeholderColor,
    this.hintColor,
    this.counterColor,
    this.sourceSheetBuilder,
  });

  /// The side of one thumbnail. 80 fits three across a 360pt screen inside a
  /// form's own margins.
  final double tileSize;
  final double tileRadius;
  final double spacing;

  /// How long the undo stays on offer. Zero turns the undo bar off entirely,
  /// for a caller that would rather confirm removals its own way.
  final Duration undoWindow;

  /// The camera glyph, the counter when it is full, the undo action and the
  /// countdown ring. Defaults to [ColorScheme.secondary].
  final Color? accentColor;

  /// The badge that takes a photo out. Defaults to [ColorScheme.error].
  final Color? removeColor;

  /// The cross on that badge. Defaults to [ColorScheme.onError].
  final Color? onRemoveColor;

  /// Tile outlines and the dashed add tile. Defaults to
  /// [ColorScheme.outlineVariant].
  final Color? borderColor;

  /// Behind a photo that will not decode, and behind the sheet's glyphs.
  /// Defaults to [ColorScheme.surfaceContainerHighest].
  final Color? placeholderColor;

  /// The subtitle under the section title. Defaults to
  /// [ColorScheme.onSurfaceVariant].
  final Color? hintColor;

  /// The "2/5" pill's background while there is still room. Defaults to
  /// [ColorScheme.surfaceContainerHighest].
  final Color? counterColor;

  /// Replaces the camera-or-gallery sheet's content with the host's own, so a
  /// host can dress it in its design system (the kit carries no palette of
  /// its own beyond the theme). It is shown in the same modal route; call
  /// [onCamera] or [onGallery] to choose (they close the sheet), or pop the
  /// route yourself to dismiss. Null keeps the kit's sheet.
  final Widget Function(
    BuildContext context,
    VoidCallback onCamera,
    VoidCallback onGallery,
  )?
  sourceSheetBuilder;

  /// The colours this config resolves to under [scheme].
  PhotoPickerColors resolve(ColorScheme scheme) => PhotoPickerColors(
    accent: accentColor ?? scheme.secondary,
    remove: removeColor ?? scheme.error,
    onRemove: onRemoveColor ?? scheme.onError,
    border: borderColor ?? scheme.outlineVariant,
    placeholder: placeholderColor ?? scheme.surfaceContainerHighest,
    hint: hintColor ?? scheme.onSurfaceVariant,
    counter: counterColor ?? scheme.surfaceContainerHighest,
  );
}

/// [PhotoPickerConfig] with every colour decided — what the widgets read.
@immutable
class PhotoPickerColors {
  const PhotoPickerColors({
    required this.accent,
    required this.remove,
    required this.onRemove,
    required this.border,
    required this.placeholder,
    required this.hint,
    required this.counter,
  });

  final Color accent;
  final Color remove;
  final Color onRemove;
  final Color border;
  final Color placeholder;
  final Color hint;
  final Color counter;
}
