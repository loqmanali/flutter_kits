enum SyncRunStatus { completed, offline, cancelled }

/// What a run did. Errors that stop a run (426, 401, 423, 403, a second 422,
/// a malformed answer, a failing handler) are thrown, not reported here.
final class SyncOutcome {
  const SyncOutcome({
    required this.status,
    required this.rowsApplied,
    required this.unregistered,
    this.skipped = const [],
  });

  final SyncRunStatus status;

  /// Rows upserted this run, per dataset that was pulled.
  final Map<String, int> rowsApplied;

  /// Readable datasets the server offered that the host has no spec for.
  final List<String> unregistered;

  /// Datasets not pulled because the server's revision is unchanged, the
  /// replica is complete and its last sync is still fresh.
  final List<String> skipped;
}

/// Where in a dataset's pass a [SyncProgress] was reported.
enum SyncPhase { pulling, reconciling }

/// Reported after every applied page, and once when a scoped dataset starts
/// its scope reconcile.
final class SyncProgress {
  const SyncProgress(this.wire, this.rows, {this.phase = SyncPhase.pulling});

  final String wire;
  final SyncPhase phase;

  /// Rows the device holds of [wire]: held before the run plus applied since.
  final int rows;
}
