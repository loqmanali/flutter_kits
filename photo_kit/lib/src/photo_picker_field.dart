import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'add_photo_tile.dart';
import 'count_pill.dart';
import 'photo_picker_config.dart';
import 'photo_preview.dart';
import 'photo_source_sheet.dart';
import 'photo_thumbnail.dart';
import 'undo_bar.dart';

/// A capped grid of photos a person adds from the camera or the gallery.
///
/// Everything the pattern needs, in one widget: the tiles, the counter that
/// makes the cap visible before it bites, the camera/gallery sheet,
/// full-screen preview, and an undo bar with a countdown so a photo removed by
/// accident comes back.
///
/// It is deliberately stateless about the photos themselves — [paths] in,
/// [onChanged] out — so it sits under whatever state management the host app
/// uses. Read [paths] as "the current list": the undo fires seconds later and
/// rebuilds from the newest one it was given, never a stale copy.
///
/// ```dart
/// PhotoPickerField(
///   paths: state.photos,
///   onChanged: (photos) => notifier.setPhotos(photos),
///   maxPhotos: 5,
///   title: 'Add photo',
///   subtitle: 'Optional. Up to five pictures.',
/// )
/// ```
class PhotoPickerField extends StatefulWidget {
  const PhotoPickerField({
    required this.paths,
    required this.onChanged,
    required this.maxPhotos,
    super.key,
    this.enabled = true,
    this.title,
    this.subtitle,
    this.labels = const PhotoPickerLabels(),
    this.config = const PhotoPickerConfig(),
  }) : assert(maxPhotos > 0, 'A picker that can hold nothing is not a picker');

  /// On-device file paths, in the order they were chosen.
  final List<String> paths;

  /// Called with the whole new list, every time it changes.
  final ValueChanged<List<String>> onChanged;

  /// The ceiling. The add tile disappears at it, the counter counts to it, and
  /// the gallery is asked for no more than what is left.
  ///
  /// Required rather than defaulted: how many photos are allowed is a decision
  /// the host makes — usually somebody else's, like an API's — and a kit
  /// guessing five would be that decision made by accident.
  final int maxPhotos;

  /// False while a save is in flight, so photos cannot change under the
  /// request that is uploading them. The tiles stay visible and stop
  /// answering.
  final bool enabled;

  /// Section heading. Omit both this and [subtitle] to render tiles alone.
  final String? title;
  final String? subtitle;

  final PhotoPickerLabels labels;
  final PhotoPickerConfig config;

  @override
  State<PhotoPickerField> createState() => _PhotoPickerFieldState();
}

/// Stateful, and holding no state of its own: the undo has to act on the list
/// as it is *when it is tapped*. `widget.paths` is always the current one; a
/// closure over a [StatelessWidget]'s field is not, and would quietly drop a
/// photo added in between.
class _PhotoPickerFieldState extends State<PhotoPickerField> {
  List<String> get _paths => widget.paths;

  int get _remaining => widget.maxPhotos - _paths.length;

  Future<void> _chooseSource() async {
    final source = await PhotoSourceSheet.show(
      context,
      labels: widget.labels,
      config: widget.config,
    );
    if (source == null || !mounted) return;
    await _pick(source);
  }

  /// ponytail: one fixed ceiling for every host — plenty for a photo someone
  /// will look at on a phone, a fraction of a 12MP original's upload. Move it
  /// to [PhotoPickerConfig] the day a host needs the full resolution.
  static const double _maxSide = 2048;
  static const int _quality = 85;

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final remaining = _remaining;
    if (remaining < 1) return;

    final List<XFile> picked;
    try {
      if (source == ImageSource.gallery && remaining > 1) {
        picked = await picker.pickMultiImage(
          limit: remaining,
          maxWidth: _maxSide,
          maxHeight: _maxSide,
          imageQuality: _quality,
        );
      } else {
        // One free gallery slot goes through here too: `pickMultiImage`
        // throws on a limit under 2, and one slot is a single pick anyway.
        // Null when the person backs out — a normal outcome, not a failure.
        final one = await picker.pickImage(
          source: source,
          maxWidth: _maxSide,
          maxHeight: _maxSide,
          imageQuality: _quality,
        );
        picked = one == null ? const [] : [one];
      }
    } on Exception {
      // Access refused — iOS throws rather than asking a second time — or no
      // camera at all. A tap that silently does nothing reads as broken.
      _tell(widget.labels.pickFailed);
      return;
    }

    if (picked.isEmpty) return;

    // `limit` is advisory: Android's "only selected photos" picker ignores it
    // and hands back everything that was ticked. The extra ones cannot be
    // kept, so the cap is applied here — and said out loud, because photos
    // disappearing without a word looks like a bug from the outside.
    final added = picked.take(remaining).toList();
    widget.onChanged([..._paths, ...added.map((file) => file.path)]);

    if (picked.length > added.length) {
      _tell(widget.labels.limitTrimmed(added.length, widget.maxPhotos));
    }
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Removing is one tap with no confirmation — a dialog for something this
  /// cheap is the worse trade. The way back is the undo bar.
  void _remove(String path) {
    final index = _paths.indexOf(path);
    if (index < 0) return;
    widget.onChanged([..._paths]..removeAt(index));

    if (widget.config.undoWindow == Duration.zero) return;
    showUndoBar(
      context,
      labels: widget.labels,
      config: widget.config,
      onUndo: () => _restore(path, index),
    );
  }

  void _restore(String path, int index) {
    final now = [..._paths];
    if (now.length >= widget.maxPhotos) return;
    now.insert(index.clamp(0, now.length), path);
    widget.onChanged(now);
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.config.resolve(Theme.of(context).colorScheme);
    final text = Theme.of(context).textTheme;
    final title = widget.title;
    final subtitle = widget.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleSmall)),
              // The cap used to become visible only when the add tile
              // vanished, which reads as a bug. A counter says it first.
              if (_paths.isNotEmpty)
                CountPill(
                  count: _paths.length,
                  max: widget.maxPhotos,
                  colors: colors,
                ),
            ],
          ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: text.bodySmall?.copyWith(color: colors.hint)),
        ],
        if (title != null || subtitle != null) const SizedBox(height: 12),
        Wrap(
          spacing: widget.config.spacing,
          runSpacing: widget.config.spacing,
          children: [
            for (final path in _paths)
              PhotoThumbnail(
                path: path,
                labels: widget.labels,
                config: widget.config,
                colors: colors,
                onView: () => PhotoPreview.show(
                  context,
                  paths: _paths,
                  initialIndex: _paths.indexOf(path),
                ),
                onRemove: widget.enabled ? () => _remove(path) : null,
              ),
            if (_paths.length < widget.maxPhotos)
              AddPhotoTile(
                label: widget.labels.addPhoto,
                config: widget.config,
                colors: colors,
                onTap: widget.enabled ? _chooseSource : null,
              ),
          ],
        ),
      ],
    );
  }
}
