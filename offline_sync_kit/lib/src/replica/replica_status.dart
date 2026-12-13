/// What a screen should say about a [ReplicaSnapshot.value].
enum ReplicaStatus {
  /// The device holds it and nothing is wrong. Age is `cachedAt`'s business.
  ok('ok'),

  /// The refresh timed out; whether it was answered is unknown.
  stale('stale'),

  /// No connection. Saved data stays.
  offline('offline'),

  /// The server was reached and could not serve the refresh. Saved data stays.
  serverUnavailable('server_unavailable'),

  /// 401 or 403: the value is withdrawn, never kept. Ends the stream.
  blocked('blocked'),

  /// The row is gone (a host's detail read decides; the kit never emits it).
  notFound('not_found'),

  /// Nothing usable is saved and the server did not answer. Never an empty ok.
  notAvailableOffline('not_available_offline');

  const ReplicaStatus(this.wire);

  final String wire;

  /// Unknown or null -> null.
  static ReplicaStatus? tryParse(String? wire) {
    for (final s in values) {
      if (s.wire == wire) return s;
    }
    return null;
  }
}
