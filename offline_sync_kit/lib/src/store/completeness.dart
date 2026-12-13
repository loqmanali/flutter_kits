/// Whether a dataset's replica is known to hold the whole authorised set.
enum Completeness {
  partial('partial'),
  complete('complete');

  const Completeness(this.wire);

  final String wire;

  /// Unknown or null -> null.
  static Completeness? tryParse(String? wire) {
    for (final c in values) {
      if (c.wire == wire) return c;
    }
    return null;
  }
}

/// The last thing the engine recorded for a dataset.
enum SyncMark {
  started('syncing'),
  synced('synced'),
  error('error'),
  rejected('rejected'),
  paused('paused'),
  failed('failed');

  const SyncMark(this.wire);

  final String wire;

  /// Unknown or null -> null.
  static SyncMark? tryParse(String? wire) {
    for (final m in values) {
      if (m.wire == wire) return m;
    }
    return null;
  }
}
