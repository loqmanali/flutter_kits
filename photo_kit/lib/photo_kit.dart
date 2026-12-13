/// A drop-in photo picker field.
///
/// One widget — [PhotoPickerField] — carries the whole pattern: a capped grid
/// of thumbnails, a counter that shows the cap before it bites, a
/// camera/gallery sheet, full-screen preview, and an undo bar with a countdown
/// so a photo removed by accident comes back.
///
/// It owns no state and no palette. Photos go in as [PhotoPickerField.paths]
/// and come back through `onChanged`; colours resolve against the host app's
/// `ColorScheme` unless [PhotoPickerConfig] overrides one; every word is in
/// [PhotoPickerLabels], so a localised app hands it its own strings.
library;

export 'src/photo_picker_config.dart'
    show PhotoPickerColors, PhotoPickerConfig, PhotoPickerLabels;
export 'src/photo_picker_field.dart' show PhotoPickerField;
export 'src/photo_preview.dart' show PhotoPreview;
export 'src/photo_source_sheet.dart' show PhotoSourceSheet;
export 'src/undo_bar.dart' show UndoCountdown, showUndoBar;
