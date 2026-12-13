/// How a dataset's row ids look on the wire.
enum SyncIdKind {
  integer('integer'),
  string('string');

  const SyncIdKind(this.wire);

  final String wire;

  /// Unknown or null -> null.
  static SyncIdKind? tryParse(String? wire) {
    for (final kind in values) {
      if (kind.wire == wire) return kind;
    }
    return null;
  }
}
