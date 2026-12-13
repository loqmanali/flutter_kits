import 'dart:ui' show Rect;

/// Hands the log to the system share sheet. A seam, so tests can see what
/// would have been shared and the file that stood behind it.
abstract interface class DevLogSharer {
  /// Shares the file at [path] under the name [fileName]. [origin] is where
  /// the share sheet points on a tablet. Completes when the sheet is done.
  Future<void> shareFile({
    required String path,
    required String fileName,
    Rect? origin,
  });

  /// Shares [text] as plain text.
  Future<void> shareText(String text, {Rect? origin});
}
