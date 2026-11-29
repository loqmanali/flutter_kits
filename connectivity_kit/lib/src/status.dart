/// What the kit currently believes about reaching the app's server.
enum ConnectivityState {
  /// Nothing checked yet.
  unknown,

  /// The app's own server answered.
  online,

  /// Not reachable; see [ConnectivityStatus.reason].
  offline,

  /// A radio is up (or a request just failed) and a probe is running.
  uncertain,
}

/// Why the kit is in its [ConnectivityState].
enum ConnectivityReason {
  /// Before the first check.
  initial,

  /// The device has no network radio (Wi-Fi/mobile/ethernet all off).
  radioNone,

  /// A radio came back or changed; probing.
  radioUp,

  /// The app's server answered the probe (or a real request succeeded).
  probeOk,

  /// Neither the app's server nor any fallback answered.
  probeFailed,

  /// A public fallback answered but the app's own server did not:
  /// internet works, our server does not.
  serverUnreachable,

  /// The app reported a failed request; probing before believing it.
  requestFailed,
}

/// Immutable state + reason pair published by `ConnectivityKit`.
class ConnectivityStatus {
  const ConnectivityStatus(this.state, this.reason);

  static const unknown = ConnectivityStatus(
    ConnectivityState.unknown,
    ConnectivityReason.initial,
  );

  final ConnectivityState state;
  final ConnectivityReason reason;

  bool get isOnline => state == ConnectivityState.online;
  bool get isOffline => state == ConnectivityState.offline;

  @override
  bool operator ==(Object other) =>
      other is ConnectivityStatus &&
      other.state == state &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(state, reason);

  @override
  String toString() => 'ConnectivityStatus(${state.name}, ${reason.name})';
}

/// What an app's HTTP client tells the kit about one real request.
enum RequestOutcome {
  /// Any HTTP response came back (even 4xx/5xx from our server).
  ok,

  /// Socket/TLS/DNS/timeout error: no response at all.
  unreachable,
}
