import 'dart:async';
import 'dart:typed_data';

/// How a tapped body ended.
typedef TapEnd = ({Uint8List bytes, int total, Object? error, bool aborted});

/// Sits between a response body and its reader: the reader gets every chunk
/// untouched and in order, the tap keeps the first [maxParseBytes] of them.
///
/// It listens to the upstream only when the reader does (so an answer nobody
/// reads is not read by the log either). A body whose reader never shows up
/// is given up on after [unlistenedTimeout]: the call finishes as aborted and
/// the upstream is cancelled, so neither the entry nor the socket is left
/// waiting for ever. [abort] does the same at once when the call is
/// cancelled.
final class ResponseTap {
  /// Taps [upstream]. [onEnd] runs once, when the body ended, failed or was
  /// given up on.
  ResponseTap({
    required this._upstream,
    required this.onEnd,
    required this.maxParseBytes,
    required Duration unlistenedTimeout,
    this.keepBytes = true,
  }) {
    _downstream = StreamController<Uint8List>(
      onListen: _listen,
      onPause: () => _subscription?.pause(),
      onResume: () => _subscription?.resume(),
      // Also runs after the end of the body; [_end] keeps the first call.
      onCancel: () async {
        try {
          _end(aborted: true);
        } finally {
          await _subscription?.cancel();
        }
      },
    );
    _timer = Timer(unlistenedTimeout, giveUp);
  }

  final Stream<Uint8List> _upstream;

  /// Called once with how the body ended.
  final void Function(TapEnd end) onEnd;

  /// How much of the body is kept.
  final int maxParseBytes;

  /// False for a body that is only counted (an image).
  final bool keepBytes;

  late final StreamController<Uint8List> _downstream;
  final BytesBuilder _buffer = BytesBuilder(copy: true);
  StreamSubscription<Uint8List>? _subscription;
  Timer? _timer;
  int _total = 0;
  bool _ended = false;
  bool _listened = false;
  bool _discarded = false;

  /// The stream to hand on in place of the upstream.
  Stream<Uint8List> get stream => _downstream.stream;

  void _listen() {
    _timer?.cancel();
    _listened = true;
    if (_discarded) {
      unawaited(_downstream.close());
      return;
    }
    _subscription = _upstream.listen(
      (chunk) {
        _total += chunk.length;
        final room = maxParseBytes - _buffer.length;
        if (keepBytes && room > 0) {
          _buffer.add(
            chunk.length <= room
                ? chunk
                : Uint8List.sublistView(chunk, 0, room),
          );
        }
        _downstream.add(chunk);
      },
      // The log's own work never stands between the reader and the end of
      // its body: whatever [_end] does, the event is passed on.
      onError: (Object e, StackTrace st) {
        try {
          _end(error: e);
        } finally {
          _downstream.addError(e, st);
        }
      },
      onDone: () {
        try {
          _end();
        } finally {
          unawaited(_downstream.close());
        }
      },
    );
  }

  /// The call was cancelled: finish the entry now, and when nobody reads the
  /// body, cancel the upstream too.
  void abort() {
    if (_listened) {
      _end(aborted: true);
    } else {
      giveUp();
    }
  }

  /// Nobody reads the body: finish as aborted and cancel the upstream.
  void giveUp() {
    if (_listened || _discarded) {
      return;
    }
    _discarded = true;
    _end(aborted: true);
    // A single-subscription stream is cancelled by listening and cancelling.
    unawaited(_upstream.listen(null).cancel());
  }

  void _end({Object? error, bool aborted = false}) {
    if (_ended) {
      return;
    }
    _ended = true;
    _timer?.cancel();
    onEnd((
      bytes: _buffer.takeBytes(),
      total: _total,
      error: error,
      aborted: aborted,
    ));
  }
}
