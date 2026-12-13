// spec: WOO-10
/// A slug as a path segment. It may be typed, or already percent-encoded as the
/// API sends non-Latin ones.
String slugSegment(String slug) => Uri.encodeComponent(
  // decodeComponent refuses non-ASCII text, so only encoded slugs go to it.
  slug.contains('%') ? Uri.decodeComponent(slug) : slug,
);
