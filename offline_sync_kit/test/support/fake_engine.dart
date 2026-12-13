import 'dart:async';

import 'package:offline_sync_kit/offline_sync_kit.dart';

/// A [SyncEngine] whose passes are finished by hand.
class FakeEngine extends SyncEngine {
  FakeEngine()
    : super(
        client: SyncClient(_NoTransport()),
        store: InMemorySyncStore(),
        datasets: const [],
      );

  /// The `only` of every pass started, in order.
  final started = <Set<String>?>[];
  final progress = <void Function(SyncProgress)?>[];
  final _open = <Completer<SyncOutcome>>[];
  var active = 0;
  var maxActive = 0;
  var cancels = 0;

  @override
  Future<SyncOutcome> sync({
    Set<String>? only,
    void Function(SyncProgress)? onProgress,
  }) {
    started.add(only);
    progress.add(onProgress);
    active++;
    if (active > maxActive) maxActive = active;
    final c = Completer<SyncOutcome>();
    _open.add(c);
    return c.future.whenComplete(() => active--);
  }

  @override
  void cancel() => cancels++;

  /// Finishes the [index]th pass started.
  void finish(int index, [SyncRunStatus status = SyncRunStatus.completed]) =>
      _open[index].complete(
        SyncOutcome(
          status: status,
          rowsApplied: const {},
          unregistered: const [],
        ),
      );

  void fail(int index, Object error) => _open[index].completeError(error);
}

class _NoTransport implements SyncTransport {
  @override
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  }) => throw UnimplementedError();
}
