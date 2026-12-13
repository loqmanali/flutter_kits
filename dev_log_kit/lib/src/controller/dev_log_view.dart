import '../domain/log_entry.dart';
import 'dev_log_filter.dart';

/// What the list shows right now: the filter, the applied search text and the
/// entries that pass both, newest first. Immutable, with a value `==`: two
/// views are equal when they show the same entries (the same instances) in
/// the same order, so a `ValueNotifier` of it notifies only on a real change.
final class DevLogView {
  /// Creates a view. [entries] is kept as given; do not change it.
  const DevLogView({
    required this.filter,
    required this.query,
    required this.entries,
    required this.total,
  });

  /// The view of an empty log with no filter and no search.
  static const empty = DevLogView(
    filter: DevLogFilter.all,
    query: '',
    entries: [],
    total: 0,
  );

  /// The chosen filter.
  final DevLogFilter filter;

  /// The applied (debounced, trimmed) search text.
  final String query;

  /// The entries that pass, newest first.
  final List<LogEntry> entries;

  /// How many entries the log holds, filtered or not.
  final int total;

  /// True when a filter or a search narrows the list.
  bool get isNarrowed => filter != DevLogFilter.all || query.isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (other is! DevLogView ||
        other.filter != filter ||
        other.query != query ||
        other.total != total ||
        other.entries.length != entries.length) {
      return false;
    }
    for (var i = 0; i < entries.length; i++) {
      if (!identical(entries[i], other.entries[i])) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    filter,
    query,
    total,
    entries.length,
    entries.isEmpty ? 0 : identityHashCode(entries.first),
  );
}
