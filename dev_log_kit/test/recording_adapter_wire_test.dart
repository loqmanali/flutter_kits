// The recorder at the bottom of Dio's pipeline: it must see everything and
// change nothing.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  group('when things go wrong on the wire', () {
    test('a connection error is recorded and rethrown', () async {
      final rig = Rig(
        Scripted(
          (o, _) => throw DioException.connectionTimeout(
            timeout: const Duration(seconds: 5),
            requestOptions: o,
          ),
        ),
      );
      await expectLater(
        rig.adapter.fetch(req(), null, null),
        throwsA(isA<DioException>()),
      );
      expect(rig.call.phase, CallPhase.failed);
      expect(rig.call.errorType, 'connectionTimeout');
      expect(rig.call.isProblem, isTrue);
    });

    test('the underlying error is kept next to the sentence of Dio', () async {
      final rig = Rig(
        Scripted(
          (o, _) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
            message: 'The connection errored',
            error: 'Failed host lookup',
          ),
        ),
      );
      await expectLater(
        rig.adapter.fetch(req(), null, null),
        throwsA(isA<DioException>()),
      );
      expect(rig.call.error, 'The connection errored\nFailed host lookup');
    });

    test('a problem+json refusal is recorded as pretty JSON', () async {
      final rig = Rig(
        Scripted(
          (_, _) => ResponseBody.fromString(
            '{"detail":"No","next_step":"Wait"}',
            422,
            headers: {
              Headers.contentTypeHeader: ['application/problem+json'],
            },
          ),
        ),
      );
      await rig.send(req());
      expect(rig.call.responseBody!.kind, BodyKind.json);
      expect(
        rig.call.responseBody!.text,
        '{\n  "detail": "No",\n  "next_step": "Wait"\n}',
      );
    });

    test(
      'an error in the middle of the body goes on, the part that came is kept',
      () async {
        final controller = StreamController<Uint8List>();
        final rig = Rig(
          Scripted(
            (_, _) =>
                ResponseBody(controller.stream, 200, headers: jsonHeaders),
          ),
        );
        final response = await rig.adapter.fetch(req(), null, null);
        final done = response.stream.toList().then<Object?>(
          (_) => null,
          onError: (Object e) => e,
        );
        controller.add(Uint8List.fromList(utf8.encode('{"a": ')));
        controller.addError(StateError('reset'));
        await controller.close();
        expect(await done, isA<StateError>());
        await rig.store.settled;
        expect(rig.call.phase, CallPhase.failed);
        expect(rig.call.responseBody!.text, '{"a": ');
        expect(rig.call.responseBody!.truncated, isTrue);
      },
    );

    test('a call the app gave up on is marked cancelled, not failed', () async {
      final cancel = Completer<void>();
      final rig = Rig(
        Scripted((o, c) async {
          await c;
          throw DioException.requestCancelled(requestOptions: o, reason: 'x');
        }),
      );
      final pending = rig.adapter.fetch(req(), null, cancel.future);
      cancel.complete();
      await expectLater(pending, throwsA(isA<DioException>()));
      expect(rig.call.cancelled, isTrue);
      expect(rig.call.isProblem, isFalse);
    });

    test('a reader that stops early stops the source too', () async {
      var cancelled = false;
      final controller = StreamController<Uint8List>(
        onCancel: () => cancelled = true,
      );
      final rig = Rig(Scripted((_, _) => ResponseBody(controller.stream, 200)));
      final response = await rig.adapter.fetch(req(), null, null);
      final sub = response.stream.listen((_) {});
      controller.add(Uint8List(10));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(cancelled, isTrue);
      expect(rig.call.bodyAborted, isTrue);
      expect(rig.call.phase, CallPhase.done);
    });

    test(
      'an answer nobody listens to finishes as aborted and cancels upstream',
      () async {
        var cancelled = false;
        final controller = StreamController<Uint8List>(
          onCancel: () => cancelled = true,
        );
        final rig = Rig(
          Scripted((_, _) => ResponseBody(controller.stream, 200)),
          unlistened: const Duration(milliseconds: 40),
        );
        await rig.adapter.fetch(req(), null, null);
        expect(rig.call.phase, CallPhase.receiving);
        await Future<void>.delayed(const Duration(milliseconds: 120));
        expect(rig.call.phase, CallPhase.done);
        expect(rig.call.bodyAborted, isTrue);
        expect(cancelled, isTrue);
      },
    );

    test(
      'a cancel future that fires on a body nobody reads finishes it at once',
      () async {
        var cancelled = false;
        final controller = StreamController<Uint8List>(
          onCancel: () => cancelled = true,
        );
        final cancel = Completer<void>();
        final rig = Rig(
          Scripted((_, _) => ResponseBody(controller.stream, 200)),
        );
        await rig.adapter.fetch(req(), null, cancel.future);
        cancel.complete();
        await Future<void>.delayed(Duration.zero);
        expect(rig.call.cancelled, isTrue);
        expect(rig.call.phase, CallPhase.done);
        expect(rig.call.bodyAborted, isTrue);
        expect(cancelled, isTrue);
      },
    );

    test(
      'one shared CancelToken: one listener, not one closure per call',
      () async {
        final shared = _CountingFuture();
        final rig = Rig(Scripted((_, _) => jsonBody({})));
        for (var i = 0; i < 25; i++) {
          await drain(await rig.adapter.fetch(req(), null, shared));
        }
        expect(shared.listeners, 1);
        shared.complete();
        await Future<void>.delayed(Duration.zero);
        // Calls that had finished are not touched by a late cancel.
        expect(rig.calls.where((c) => c.cancelled), isEmpty);
      },
    );
  });

  group('a token that expired', () {
    test('the replay points back at the attempt it replaced', () async {
      var n = 0;
      final rig = Rig(
        Scripted((_, _) => jsonBody({}, status: n++ == 0 ? 401 : 200)),
      );
      final options = req();
      await rig.send(options);
      options.extra[DevLogExtra.replayOf] = true;
      await rig.send(options);
      final first = rig.calls[0];
      final second = rig.calls[1];
      expect(second.replay, isTrue);
      expect(first.retriedAs, second.id);
      expect(first.isProblem, isFalse);
      expect(second.isProblem, isFalse);
    });
  });

  group('a problem in the log is not a problem in the app', () {
    test('an object that cannot print itself is named, not fatal', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({'ok': true})));
      final bytes = await rig.send(
        req(method: 'POST', data: {'x': _Unprintable()}),
      );
      expect(utf8.decode(bytes), contains('ok'));
      expect(rig.call.requestBody!.text, contains('<_Unprintable>'));
    });

    test('a log that breaks hands the call on and says nothing', () async {
      final rig = Rig(
        Scripted((_, _) => jsonBody({'ok': true})),
        clock: () => throw const FormatException('broken clock'),
      );
      final bytes = await rig.send(req());
      expect(utf8.decode(bytes), contains('ok'));
      expect(rig.calls, isEmpty);
    });

    test('maxBodyChars must be positive', () {
      expect(
        () => InAppDevLog(maxBodyChars: 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}

class _Unprintable {
  @override
  String toString() => throw const FormatException('no text for you');
}

/// A future that counts how many listeners were attached to it.
class _CountingFuture implements Future<void> {
  final _completer = Completer<void>();
  int listeners = 0;

  void complete() => _completer.complete();

  @override
  Future<R> then<R>(
    FutureOr<R> Function(void value) onValue, {
    Function? onError,
  }) {
    listeners++;
    return _completer.future.then(onValue, onError: onError);
  }

  @override
  Future<void> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) => _completer.future.catchError(onError, test: test);

  @override
  Future<void> whenComplete(FutureOr<void> Function() action) =>
      _completer.future.whenComplete(action);

  @override
  Stream<void> asStream() => _completer.future.asStream();

  @override
  Future<void> timeout(
    Duration timeLimit, {
    FutureOr<void> Function()? onTimeout,
  }) => _completer.future.timeout(timeLimit, onTimeout: onTimeout);
}
