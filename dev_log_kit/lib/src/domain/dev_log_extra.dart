/// The `RequestOptions.extra` keys the recorder reads. The host sets them on
/// the request; the kit never writes into a request.
abstract final class DevLogExtra {
  /// `String`: the host's name for the operation (`verifyOtp`).
  static const operation = 'devLog.operation';

  /// `true`, or the `int` id of an earlier entry: this send repeats an
  /// earlier attempt (a replay after a token refresh). With `true` the
  /// earlier attempt is found through the request object itself, which a
  /// replay reuses.
  static const replayOf = 'devLog.replayOf';

  /// `int`: the id of the entry that replaced this call, for a host that
  /// already knows it. The recorder normally derives it from [replayOf].
  static const retriedAs = 'devLog.retriedAs';
}
