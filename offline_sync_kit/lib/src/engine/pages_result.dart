/// How one run of the page loop ended.
final class PagesResult {
  const PagesResult(this.rows, {required this.paused, this.scopeRevision});

  /// Rows upserted by this run of the loop.
  final int rows;

  /// Cancelled between pages; the pass is not finished.
  final bool paused;

  /// `scope_revision` of the last page, when the server sent one.
  final String? scopeRevision;
}
