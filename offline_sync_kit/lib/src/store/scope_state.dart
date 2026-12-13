/// What a dataset was last reconciled against (all of it opaque).
final class ScopeState {
  const ScopeState({this.revision, this.checkedAt, this.extra = const {}});

  /// The server's `scope_revision` token.
  final String? revision;

  /// When that reconciliation finished.
  final DateTime? checkedAt;

  /// The keys the server sent next to the id list. The kit stores them and
  /// never reads them; the host's handler does.
  final Map<String, Object?> extra;
}
