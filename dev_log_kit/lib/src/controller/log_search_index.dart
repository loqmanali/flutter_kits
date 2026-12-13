import '../domain/dev_event_kind.dart';
import '../domain/log_entry.dart';
import 'dev_log_filter.dart';
import 'log_text.dart';

/// Filter and search over entries. The lowercase text of an entry is made
/// once and cached on the entry instance: an update makes a new instance, so
/// the cache can never be stale, and a search over every body the log holds
/// costs one `contains` per entry on each keystroke.
final class LogSearchIndex {
  /// Creates an index with an empty cache.
  LogSearchIndex();

  final Expando<_Text> _cache = Expando<_Text>('devLogSearch');

  static final _entryNumber = RegExp(r'^#(\d{1,9})$');

  /// True when [entry] passes [filter] and [query]. A query of three letters
  /// or more also looks inside bodies; `#12` asks for an entry by number.
  bool matches(LogEntry entry, DevLogFilter filter, String query) {
    if (!_passes(entry, filter)) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    final number = int.tryParse(_entryNumber.firstMatch(query)?.group(1) ?? '');
    if (number != null) {
      // The entry of that number and the attempt it was replaced by.
      return entry.id == number ||
          (entry is ApiCall && entry.retriedAs == number);
    }
    final text = _textOf(entry);
    final q = query.toLowerCase();
    return text.head.contains(q) || (q.length >= 3 && text.body.contains(q));
  }

  static bool _passes(LogEntry entry, DevLogFilter filter) => switch (filter) {
    DevLogFilter.all => true,
    DevLogFilter.problems => entry.isProblem,
    DevLogFilter.calls => entry is ApiCall,
    DevLogFilter.events => entry is AppEvent,
    DevLogFilter.bluetooth =>
      entry is AppEvent && entry.kind == DevEventKind.bluetooth,
  };

  _Text _textOf(LogEntry entry) => _cache[entry] ??= switch (entry) {
    AppEvent() => _Text(
      '${entry.message}\n${LogText.eventKind(entry.kind)}'.toLowerCase(),
      (entry.detail ?? '').toLowerCase(),
    ),
    ApiCall() => _Text(
      [
        entry.method,
        entry.path,
        entry.query,
        entry.origin,
        entry.operation,
        entry.requestId,
        LogText.status(entry),
        entry.errorType,
        entry.error,
        entry.outcome?.type,
        entry.outcome?.code,
        entry.outcome?.message,
      ].whereType<String>().join('\n').toLowerCase(),
      [
        entry.requestBody?.text,
        entry.responseBody?.text,
        entry.outcome?.detail,
      ].whereType<String>().join('\n').toLowerCase(),
    ),
  };
}

final class _Text {
  const _Text(this.head, this.body);
  final String head;
  final String body;
}
