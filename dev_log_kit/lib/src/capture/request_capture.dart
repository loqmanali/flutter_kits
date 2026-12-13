import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../domain/body_kind.dart';
import '../domain/captured_body.dart';
import '../redaction/body_side.dart';
import '../redaction/scrubber.dart';
import 'capture_job.dart';
import 'content_type.dart';

/// What to do with a request's body: either it is [ready] (a form, a binary
/// summary), or a [job] has to be run (JSON and text), possibly off the main
/// isolate. Both null when the request has no body.
typedef RequestPlan = ({CapturedBody? ready, CaptureJob? job});

/// Reads `RequestOptions.data` into a [RequestPlan], capped like a response.
abstract final class RequestCapture {
  static final _extension = RegExp(r'\.[A-Za-z0-9]{1,8}$');

  /// The plan for [options]. [scrubber] masks form fields and collects their
  /// raw values; [length] is the `Content-Length` when the app set one.
  static RequestPlan plan(
    RequestOptions options, {
    required Scrubber scrubber,
    required String? contentType,
    required int? length,
    required int maxParseBytes,
    required int maxBodyChars,
  }) {
    final Object? data = options.data;
    if (data == null) {
      return (ready: null, job: null);
    }
    if (data is FormData) {
      return (ready: _form(data, scrubber, contentType, length), job: null);
    }
    // A `List<int>` is bytes, whatever its class: it is never JSON here.
    if (data is TypedData || data is Stream || data is List<int>) {
      final size = data is TypedData
          ? data.lengthInBytes
          : data is List<int>
          ? data.length
          : -1;
      return (
        ready: CapturedBody(
          kind: BodyKind.binary,
          text: '',
          bytes: length ?? size,
          contentType: contentType,
        ),
        job: null,
      );
    }
    final String? text = switch (data) {
      String() => data,
      Map() || List() => _encode(data),
      _ => null,
    };
    if (text == null) {
      // An object the log does not know: say so, show nothing of it.
      return (
        ready: CapturedBody(
          kind: BodyKind.binary,
          text: '',
          bytes: length ?? -1,
          contentType: contentType,
        ),
        job: null,
      );
    }
    final whole = text.length <= maxParseBytes;
    return (
      ready: null,
      job: CaptureJob(
        redactor: scrubber.redactor,
        side: BodySide.request,
        totalBytes: length ?? ContentType.utf8Length(text),
        maxBodyChars: maxBodyChars,
        text: whole ? text : text.substring(0, maxParseBytes),
        contentType: contentType,
        complete: whole,
      ),
    );
  }

  // Written through a walk of our own: `jsonEncode` turns any failure of
  // `toEncodable` into an Error, and a cyclic map into another.
  static String _encode(Object data) => jsonEncode(_plain(data, 0));

  static Object? _plain(Object? v, int depth) {
    if (v == null || v is num || v is bool || v is String) {
      return v;
    }
    if (depth > 40) {
      return '…';
    }
    if (v is Map) {
      return {
        for (final e in v.entries) _text(e.key): _plain(e.value, depth + 1),
      };
    }
    if (v is Iterable) {
      return [for (final x in v) _plain(x, depth + 1)];
    }
    return _text(v);
  }

  static String _text(Object? v) {
    try {
      return '$v';
    } on Exception {
      return '<${v.runtimeType}>';
    }
  }

  static CapturedBody _form(
    FormData data,
    Scrubber scrubber,
    String? contentType,
    int? length,
  ) {
    final lines = [
      for (final f in data.fields)
        '${f.key}: ${scrubber.formField(f.key, f.value)}',
      for (final f in data.files) '${f.key}: ${_fileFacts(f.value)}',
    ];
    final text = lines.join('\n');
    return CapturedBody(
      kind: BodyKind.form,
      text: text,
      bytes: length ?? -1,
      contentType: contentType,
      shownBytes: ContentType.utf8Length(text),
    );
  }

  /// A file part: its extension, type and size, never its name (a name can
  /// carry a person's name or a document title).
  static String _fileFacts(MultipartFile file) {
    final extension =
        _extension.firstMatch(file.filename ?? '')?.group(0) ?? 'no extension';
    return 'file ($extension, ${file.contentType ?? 'unknown type'}, '
        '${file.length} bytes)';
  }
}
