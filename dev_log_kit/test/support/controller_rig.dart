import 'dart:io';
import 'dart:ui' show Rect;

import 'package:dev_log_kit/dev_log_kit.dart';

import 'helpers.dart';

/// Records what would have been shared, and what stood behind it.
class FakeSharer implements DevLogSharer {
  final shared = <({String name, String text, bool existed, Rect? origin})>[];
  final texts = <String>[];
  String? lastPath;
  Object? failWith;

  @override
  Future<void> shareFile({
    required String path,
    required String fileName,
    Rect? origin,
  }) async {
    lastPath = path;
    final file = File(path);
    shared.add((
      name: fileName,
      text: file.readAsStringSync(),
      existed: file.existsSync(),
      origin: origin,
    ));
    final error = failWith;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> shareText(String text, {Rect? origin}) async => texts.add(text);
}

class ThrowingPersistence implements DevLogPersistence {
  @override
  String? get(String key) => throw const FormatException('get');

  @override
  Future<void> set(String key, String value) =>
      Future.error(const FormatException('set'));
}

const info = LogSessionInfo(
  appName: 'Example',
  version: '1.4.0',
  build: '212',
  platform: 'iOS 19',
  apiBaseUrl: 'https://user:pw@api.example.com/v1?token=abcdef123456',
  language: 'en',
  notes: ['Device: test phone'],
);

class ControllerRig {
  ControllerRig({
    DevLogStore? store,
    LogExporter exporter = const LogExporter(),
    DevLogPersistence? persistence,
    List<String>? notes,
  }) : log = InAppDevLog(redactor: redactor, store: store),
       temp = Directory.systemTemp.createTempSync('dev_log_test_') {
    controller = DevLogController(
      log: log,
      sessionInfo: () => notes == null
          ? info
          : LogSessionInfo(
              appName: info.appName,
              version: info.version,
              build: info.build,
              platform: info.platform,
              apiBaseUrl: info.apiBaseUrl,
              notes: notes,
            ),
      sharer: sharer,
      persistence: persistence,
      searchDebounce: const Duration(milliseconds: 20),
      exporter: exporter,
      tempRoot: temp,
      clock: () => DateTime(2026, 12, 8, 14, 3, 22),
    );
  }

  final InAppDevLog log;
  final Directory temp;
  final sharer = FakeSharer();
  late final DevLogController controller;

  DevLogStore get store => log.store;

  /// Waits for the store's notification to reach the controller.
  Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 5));

  void dispose() {
    controller.dispose();
    store.dispose();
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  }
}
