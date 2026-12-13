import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import 'dev_log_sharer.dart';

/// The real share sheet, through `share_plus`.
final class SystemDevLogSharer implements DevLogSharer {
  /// Creates the system sharer.
  const SystemDevLogSharer();

  @override
  Future<void> shareFile({
    required String path,
    required String fileName,
    Rect? origin,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'text/plain', name: fileName)],
      fileNameOverrides: [fileName],
      sharePositionOrigin: origin,
    ),
  );

  @override
  Future<void> shareText(String text, {Rect? origin}) => SharePlus.instance
      .share(ShareParams(text: text, sharePositionOrigin: origin));
}
