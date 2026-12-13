/// What a [PullQueue] is doing.
enum QueuePhase { idle, running, paused }

/// Why queued work is not starting.
enum QueuePauseReason {
  /// No connection: nothing starts until the online signal returns.
  offline,

  /// The app is in the background: only a user refresh starts.
  background,
}

final class QueueState {
  const QueueState(this.phase, {this.reason, this.waiting = 0});

  final QueuePhase phase;

  /// Set exactly when [phase] is [QueuePhase.paused].
  final QueuePauseReason? reason;

  /// Requests waiting behind the running one (or behind the pause).
  final int waiting;

  @override
  bool operator ==(Object other) =>
      other is QueueState &&
      other.phase == phase &&
      other.reason == reason &&
      other.waiting == waiting;

  @override
  int get hashCode => Object.hash(phase, reason, waiting);

  @override
  String toString() => 'QueueState($phase, reason: $reason, waiting: $waiting)';
}
