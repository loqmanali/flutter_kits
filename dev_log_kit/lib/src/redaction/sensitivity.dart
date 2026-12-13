/// How the value of a field, header or query parameter is hidden.
enum Sensitivity {
  /// Shown as it is: the tester sees everything but credentials.
  none,

  /// Passwords and one-time codes: nothing of the value is shown.
  credential,

  /// Access, refresh, ID and push tokens, signatures, API keys: replaced by
  /// a length and a short salted fingerprint, so two calls can be seen to
  /// carry the same token without the token being there.
  token,
}
