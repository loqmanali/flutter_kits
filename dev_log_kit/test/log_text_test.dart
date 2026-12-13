// The log as text.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

final at = DateTime(2026, 12, 8, 14, 3, 22, 118);

ApiCall call({
  int? status = 400,
  CallPhase phase = CallPhase.done,
  bool cancelled = false,
  bool replay = false,
  int? retriedAs,
  DevCallOutcome? outcome,
  CapturedBody? requestBody,
  List<HeaderLine> requestHeaders = const [],
}) => ApiCall(
  id: 7,
  at: at,
  method: 'POST',
  origin: 'https://api.example.com',
  path: '/v1/auth/verify',
  query: 'lang=ar',
  operation: 'verifyOtp',
  requestId: 'rid-9',
  status: status,
  statusMessage: 'Bad Request',
  phase: phase,
  cancelled: cancelled,
  replay: replay,
  retriedAs: retriedAs,
  outcome: outcome,
  requestBody: requestBody,
  requestHeaders: requestHeaders,
  duration: const Duration(milliseconds: 212),
  timeToHeaders: const Duration(milliseconds: 180),
);

void main() {
  test('small pieces', () {
    expect(LogFormat.time(at), '14:03:22.118');
    expect(LogFormat.fileStamp(at), '20261208-140322');
    expect(LogFormat.duration(const Duration(milliseconds: 184)), '184 ms');
    expect(LogFormat.duration(const Duration(milliseconds: 2410)), '2.41 s');
    expect(LogFormat.size(812), '812 B');
    expect(LogFormat.size(4300), '4.2 kB');
    expect(LogFormat.size(-1), '?');
    expect(LogFormat.isolate('2.41 s'), '\u20662.41 s\u2069');
  });

  test('a call line and the state of a call without a status', () {
    expect(LogText.callLine(call()), 'POST /v1/auth/verify -> 400 (212 ms)');
    expect(LogText.callLine(call(replay: true)), endsWith('(212 ms, replay)'));
    expect(
      LogText.status(call(status: null, phase: CallPhase.failed)),
      'failed',
    );
    expect(LogText.status(call(status: null, cancelled: true)), 'cancelled');
    expect(LogText.status(call(status: null, phase: CallPhase.sent)), '...');
  });

  test('one call in full, in a fixed order', () {
    final text = LogText.call(
      call(
        outcome: const DevCallOutcome.failed(
          type: 'ApiFailure',
          code: 'OTP_INVALID',
          status: 400,
          message: 'wrong',
          detail: 'field code: INVALID',
        ),
        requestHeaders: const [(name: 'accept', value: 'json')],
        requestBody: const CapturedBody(
          kind: BodyKind.json,
          text: '{\n  "a": 1\n}',
          bytes: 9,
          contentType: 'application/json',
        ),
      ),
    );
    final lines = text.split('\n');
    expect(lines.first, startsWith('#7  2026-12-08 14:03:22.118 '));
    expect(
      text,
      contains('URL: POST https://api.example.com/v1/auth/verify?lang=ar'),
    );
    expect(text, contains('Operation: verifyOtp'));
    expect(text, contains('X-Request-Id: rid-9'));
    expect(text, contains('Status: 400 Bad Request'));
    expect(text, contains('Timing: headers after 180 ms, total 212 ms'));
    expect(
      text,
      contains('App result: ApiFailure OTP_INVALID (HTTP 400): wrong'),
    );
    expect(text, contains('  field code: INVALID'));
    expect(text, contains('Request body (JSON · application/json · 9 B):'));
    expect(
      text.indexOf('Request headers:'),
      lessThan(text.indexOf('Response headers:')),
    );
  });

  test(
    'a call without an answer has no response part; a refreshed token is said',
    () {
      final text = LogText.call(
        call(status: null, phase: CallPhase.failed, retriedAs: 8),
      );
      expect(text, isNot(contains('Response headers')));
      expect(text, contains('sent the call again as #8'));
    },
  );

  test('a body that was not captured is named, not printed', () {
    const body = CapturedBody(
      kind: BodyKind.binary,
      text: '',
      bytes: 2048,
      contentType: 'image/png',
    );
    expect(
      LogText.bodyFacts(body),
      'binary, not captured · image/png · 2.0 kB',
    );
  });

  test('events: a repeat count, a detail, the kind label', () {
    final text = LogText.event(
      AppEvent(
        id: 3,
        at: at,
        kind: DevEventKind.error,
        message: 'boom',
        detail: '#0 a\n#1 b',
        repeats: 4,
      ),
    );
    expect(text, contains('ERROR: boom  (x4)'));
    expect(text, endsWith('  #0 a\n  #1 b'));
  });

  test('what counts as a problem', () {
    expect(call(status: 200).isProblem, isFalse);
    expect(call().isProblem, isTrue);
    expect(call(cancelled: true).isProblem, isFalse);
    expect(call(retriedAs: 9).isProblem, isFalse);
    expect(
      call(
        status: 200,
        outcome: const DevCallOutcome.failed(type: 'T', code: 'C'),
      ).isProblem,
      isTrue,
    );
    expect(
      call(status: 200, outcome: const DevCallOutcome.ok()).isProblem,
      isFalse,
    );
    expect(
      AppEvent(
        id: 1,
        at: at,
        kind: DevEventKind.bluetooth,
        message: 'x',
      ).isProblem,
      isFalse,
    );
  });

  group('cURL', () {
    test('a command to run; masked values are named', () {
      final masked = CurlCommand.of(
        call(
          requestHeaders: const [
            (
              name: 'Authorization',
              value: 'Bearer «redacted · 20 chars · #ab12cd34»',
            ),
            (name: 'content-length', value: '9'),
            (name: 'accept-encoding', value: 'gzip'),
          ],
          requestBody: const CapturedBody(
            kind: BodyKind.json,
            text: '{\n  "a": "it\'s"\n}',
            bytes: 9,
          ),
        ),
      );
      expect(masked, startsWith('# Replace the masked values'));
      expect(masked, contains("-H 'Authorization: Bearer «redacted"));
      expect(masked, isNot(contains('content-length')));
      expect(masked, contains('--compressed'));
      expect(masked, contains(r"""--data-raw '{"a":"it'\''s"}'"""));
    });

    test('nothing masked, nothing to replace', () {
      expect(
        CurlCommand.of(call()),
        startsWith(
          "curl -X POST 'https://api.example.com/v1/auth/verify?lang=ar'",
        ),
      );
    });
  });
}
