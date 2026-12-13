/// Which way a body travels. `code` is the one-time code in a request and an
/// error code in an answer, so it is sensitive in a request only.
enum BodySide {
  /// Sent by the app.
  request,

  /// Received by the app.
  response,
}
