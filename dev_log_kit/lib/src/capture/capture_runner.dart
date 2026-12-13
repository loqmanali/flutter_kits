import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'body_capture.dart';
import 'capture_job.dart';

/// Runs a [CaptureJob]: inline when it is small, on another isolate when it
/// is large, so decoding, masking and pretty-printing a megabyte never
/// happens on the thread that draws frames.
abstract final class CaptureRunner {
  /// Bodies above this size (bytes or characters) leave the main isolate.
  static const offThreadFrom = 64 * 1024;

  /// True when [job] is large enough to leave the main isolate.
  static bool isHeavy(CaptureJob job) => !kIsWeb && job.size > offThreadFrom;

  /// The result of [job] now, on this isolate.
  static CaptureResult inline(CaptureJob job) => captureBody(job);

  /// The result of [job], computed on another isolate; inline when no
  /// isolate can be started.
  static Future<CaptureResult> offThread(CaptureJob job) async {
    if (!isHeavy(job)) {
      return captureBody(job);
    }
    try {
      return await _spawn(job);
    } on IsolateSpawnException {
      return captureBody(job);
    }
  }

  // A static method, so the closure captures the job and nothing else.
  static Future<CaptureResult> _spawn(CaptureJob job) =>
      Isolate.run(() => captureBody(job));
}
