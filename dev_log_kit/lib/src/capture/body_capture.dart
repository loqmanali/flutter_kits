import 'dart:convert';

import '../domain/body_kind.dart';
import '../domain/captured_body.dart';
import '../redaction/key_classifier.dart';
import '../redaction/scrubber.dart';
import '../redaction/sensitivity.dart';
import 'capture_job.dart';
import 'content_type.dart';

/// Turns a [CaptureJob] into a masked, pretty-printed, size-capped body.
/// Pure and top-level, so the same code runs inline and in an isolate.
CaptureResult captureBody(CaptureJob job) {
  final scrubber = job.redactor.scrubber();
  return CaptureResult(_capture(job, scrubber), scrubber.secrets);
}

CapturedBody? _capture(CaptureJob job, Scrubber scrubber) {
  if (job.totalBytes == 0) {
    return null;
  }
  if (!job.captured) {
    return _binary(job);
  }
  final raw = job.bytes;
  final String text = raw != null
      ? ContentType.decode(raw, job.contentType)
      : job.text ?? '';
  // No content type and not text: an image or a file after all.
  if (text.contains('\u0000')) {
    return _binary(job);
  }
  final whole = job.complete && (raw == null || job.totalBytes <= raw.length);
  if (whole && _looksJson(text, job.contentType)) {
    try {
      return _shape(
        BodyKind.json,
        const JsonEncoder.withIndent('  ')
            .convert(scrubber.json(jsonDecode(text), job.side)),
        job,
        complete: true,
      );
    } on FormatException {
      // Not JSON after all: kept as text below.
    }
  }
  final urlEncoded = (job.contentType ?? '').toLowerCase().contains(
    'x-www-form-urlencoded',
  );
  return _shape(
    BodyKind.text,
    urlEncoded && !_looksJson(text, job.contentType)
        ? _urlEncodedForm(text, job, scrubber)
        : scrubber.text(text),
    job,
    complete: whole,
  );
}

/// `a=1&b=2` judged pair by pair on the decoded names, so that a `code` sent
/// by the app is hidden as it is in JSON.
String _urlEncodedForm(String text, CaptureJob job, Scrubber scrubber) =>
    [for (final pair in text.split('&')) _formPair(pair, job, scrubber)]
        .join('&');

String _formPair(String pair, CaptureJob job, Scrubber scrubber) {
  final i = pair.indexOf('=');
  if (i < 0) {
    return scrubber.text(pair);
  }
  final name = KeyClassifier.unescape(pair.substring(0, i));
  final value = pair.substring(i + 1);
  final how = scrubber.classify(name, side: job.side, value: value);
  final shown = how == Sensitivity.none
      ? scrubber.string(value)
      : scrubber.hide(how, value);
  return '${pair.substring(0, i)}=$shown';
}

bool _looksJson(String text, String? contentType) {
  final start = text.trimLeft();
  return (contentType ?? '').toLowerCase().contains('json') ||
      start.startsWith('{') ||
      start.startsWith('[');
}

CapturedBody _binary(CaptureJob job) => CapturedBody(
  kind: BodyKind.binary,
  text: '',
  bytes: job.totalBytes,
  contentType: job.contentType,
);

CapturedBody _shape(
  BodyKind kind,
  String masked,
  CaptureJob job, {
  required bool complete,
}) {
  final cut = _cut(masked, job.maxBodyChars);
  return CapturedBody(
    kind: kind,
    text: cut,
    bytes: job.totalBytes,
    contentType: job.contentType,
    truncated: !complete || cut.length < masked.length,
    shownBytes: ContentType.utf8Length(cut),
  );
}

String _cut(String text, int max) {
  if (text.length <= max) {
    return text;
  }
  var end = max;
  // Never end on half of a character pair.
  final last = text.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) {
    end--;
  }
  return text.substring(0, end);
}
