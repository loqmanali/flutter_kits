/// How a captured body is shown.
enum BodyKind {
  /// Pretty-printed JSON.
  json,

  /// Plain text, HTML or anything else readable.
  text,

  /// Multipart form: fields and file facts, never file content.
  form,

  /// Not captured (image, PDF, upload stream, base64 blob): only its size.
  binary,
}
