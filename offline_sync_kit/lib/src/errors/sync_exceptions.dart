/// Everything the kit raises on purpose. Sealed so a caller can switch over it
/// exhaustively.
sealed class SyncException implements Exception {
  const SyncException(this.message);

  /// Display text only, never a reason to branch.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// 426 `unsupported_contract`: this client is too old. Stop, ask for an update.
final class SyncContractUnsupported extends SyncException {
  const SyncContractUnsupported(super.message);
}

/// 423 `sync_disabled`, or the handshake kill switch is off.
final class SyncDisabled extends SyncException {
  const SyncDisabled(super.message);
}

/// 403 `forbidden`: the user may not sync. Not a connectivity signal.
final class SyncForbidden extends SyncException {
  const SyncForbidden(super.message);
}

/// 401: hand control to the app's auth flow; unsent work is kept.
final class SyncUnauthorized extends SyncException {
  const SyncUnauthorized(super.message);
}

/// 422 `cursor_expired` / `invalid_cursor`: baseline that dataset again.
final class SyncCursorExpired extends SyncException {
  const SyncCursorExpired(super.message);
}

/// 409 `reset_required`: the server wiped the dataset; drop rows, baseline.
final class SyncCursorReset extends SyncException {
  const SyncCursorReset(super.message, {this.resetAt});

  /// Server reset epoch (unix seconds) when the server sent one.
  final int? resetAt;
}

/// The transport got no answer at all (as opposed to a 4xx answer).
final class SyncOfflineException extends SyncException {
  const SyncOfflineException(super.message);
}

/// The server answered, but not with what the contract promises.
final class SyncProtocolException extends SyncException {
  const SyncProtocolException(super.message);
}
