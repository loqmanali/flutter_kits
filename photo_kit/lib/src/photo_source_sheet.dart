import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'photo_picker_config.dart';

/// Camera or gallery, as a sheet with a handle to drag it away, a title saying
/// what the choice is for, and a close button — rather than two bare list rows
/// with no heading.
///
/// Returns the chosen [ImageSource], or null if the sheet was dismissed.
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({
    required this.labels,
    required this.config,
    super.key,
  });

  final PhotoPickerLabels labels;
  final PhotoPickerConfig config;

  static Future<ImageSource?> show(
    BuildContext context, {
    required PhotoPickerLabels labels,
    required PhotoPickerConfig config,
  }) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      // The sheet paints its own bottom inset, so it can sit under the gesture
      // bar rather than above a grey strip.
      useSafeArea: false,
      builder: (sheetContext) =>
          config.sourceSheetBuilder?.call(
            sheetContext,
            () => Navigator.of(sheetContext).pop(ImageSource.camera),
            () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ) ??
          PhotoSourceSheet(labels: labels, config: config),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = config.resolve(theme.colorScheme);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        // The gesture bar, not the keyboard: nothing here takes typing.
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  labels.addPhoto,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 22),
                color: colors.hint,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SourceOption(
            icon: Icons.photo_camera_outlined,
            label: labels.takePhoto,
            colors: colors,
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          const SizedBox(height: 12),
          _SourceOption(
            icon: Icons.photo_library_outlined,
            label: labels.chooseFromGallery,
            colors: colors,
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}

/// One row of the sheet: an accented glyph in a soft square, then the words.
///
/// Card-shaped rather than a list row, and 68 tall, so the whole row is a
/// comfortable target rather than a line of text with a tiny icon beside it.
class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final PhotoPickerColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.placeholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 22, color: colors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
