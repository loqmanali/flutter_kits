import 'dart:typed_data';

import '../domain/captured_body.dart';
import '../redaction/body_side.dart';
import '../redaction/redactor.dart';

/// Everything needed to turn one body into a [CapturedBody]: plain data, so
/// it can be handed to an isolate. Exactly one of [bytes] and [text] is set.
final class CaptureJob {
  /// Creates a job.
  const CaptureJob({
    required this.redactor,
    required this.side,
    required this.totalBytes,
    required this.maxBodyChars,
    this.bytes,
    this.text,
    this.contentType,
    this.captured = true,
    this.complete = true,
  });

  /// The rules and the salt.
  final Redactor redactor;

  /// Request or response.
  final BodySide side;

  /// Size on the wire, in bytes (-1 when unknown).
  final int totalBytes;

  /// The masked text is kept up to this length.
  final int maxBodyChars;

  /// The part of a response body that was read.
  final Uint8List? bytes;

  /// A request body that is already text.
  final String? text;

  /// The `Content-Type`, as sent.
  final String? contentType;

  /// False for a type that is only counted (image, PDF).
  final bool captured;

  /// False when the body ended early (aborted, failed).
  final bool complete;

  /// How much there is to work through.
  int get size => bytes?.length ?? text?.length ?? 0;
}

/// The result of a [CaptureJob]: the body and the raw credentials in it.
final class CaptureResult {
  /// Creates a result.
  const CaptureResult(this.body, this.secrets);

  /// Null when there was no body.
  final CapturedBody? body;

  /// Mask to raw value.
  final Map<String, String> secrets;
}
