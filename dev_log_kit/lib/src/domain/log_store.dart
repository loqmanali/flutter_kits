import 'dart:async';
import 'dart:collection';

import 'dev_event_kind.dart';
import 'log_entry.dart';

/// The log itself: the newest entries, in memory only while the app runs
/// (an export writes a temporary file for the share sheet and deletes it
/// afterwards; the store itself never touches the disk).
///
/// Bounded three ways, so a long test session cannot grow without limit:
/// at most [maxEntries] calls and events, at most [maxErrorEntries] error
/// entries in a ring of their own (an error storm cannot push the API
/// history out), and about [maxWeight] characters in all. The oldest leave
/// first; [dropped] counts them. Everything kept per entry id (the raw
/// credential values behind the masks) leaves with the entry.
///
/// Writing never calls a listener: [changes] fires later, once per burst.
/// That makes it safe to write from anywhere, a build or layout included.
final class DevLogStore {
  /// Creates a store. [quietDelay] spaces the notifications of a `quiet`
  /// update (see [update]).
  DevLogStore({
    this.maxEntries = 500,
    this.maxErrorEntries = 100,
    this.maxWeight = 12 * 1024 * 1024,
    this.quietDelay = const Duration(milliseconds: 500),
  }) : assert(maxEntries > 0, 'maxEntries must be positive'),
       assert(maxErrorEntries > 0, 'maxErrorEntries must be positive'),
       assert(maxWeight > 0, 'maxWeight must be positive');

  /// Calls and events kept (errors have their own ring).
  final int maxEntries;

  /// Error and failure events kept.
  final int maxErrorEntries;

  /// Characters kept in all, credentials' raw values included.
  final int maxWeight;

  /// The wait before a `quiet` update reaches the listeners.
  final Duration quietDelay;

  // Insertion-ordered, so ids ascend; replacing a value keeps its place.
  final LinkedHashMap<int, LogEntry> _entries = LinkedHashMap<int, LogEntry>();
  final Queue<int> _plain = Queue<int>();
  final Queue<int> _errors = Queue<int>();
  final Map<int, Map<String, String>> _secrets = {};
  final Map<int, int> _secretWeight = {};
  final Expando<int> _links = Expando<int>('devLogEntry');
  final Set<Future<void>> _pending = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;
  int _weight = 0;
  int _dropped = 0;
  bool _microtaskPending = false;
  Timer? _quietTimer;

  /// Fires after the log changed, never during the change itself.
  Stream<void> get changes => _changes.stream;

  /// Entries held now.
  int get length => _entries.length;

  /// Entries that left because the log was full (since the last [clear]).
  int get dropped => _dropped;

  /// The id of the newest entry ever added (0 when there was none).
  int get lastId => _nextId - 1;

  /// Characters held now.
  int get weight => _weight;

  /// Oldest first.
  List<LogEntry> snapshot() => List<LogEntry>.unmodifiable(_entries.values);

  /// The entry [id], or null once it has left the log.
  LogEntry? operator [](int id) => _entries[id];

  /// The newest entry, when it is still in the log.
  LogEntry? get last => _entries[lastId];

  /// The raw credential values behind the masks of entry [id] (mask to raw
  /// value). Empty when there are none.
  Map<String, String> secretsOf(int id) => _secrets[id] ?? const {};

  /// Adds the entry [build] makes for its new id, and returns that id.
  /// [secrets] are the raw values behind the masks in the entry.
  int add(LogEntry Function(int id) build, {Map<String, String>? secrets}) {
    final id = _nextId++;
    final entry = build(id);
    _entries[id] = entry;
    _ring(entry).add(id);
    _weight += entry.weight;
    _keepSecrets(id, secrets);
    _trim();
    _changed();
    return id;
  }

  /// Replaces entry [id]. Does nothing when it has already left the log.
  /// New [secrets] are added to the entry's. A [quiet] update (an error
  /// counted once more) still reaches listeners, but at most once per
  /// [quietDelay], so a screen that fails on every frame cannot be asked to
  /// rebuild on every frame by its own log.
  void update(
    int id,
    LogEntry Function(LogEntry current) change, {
    Map<String, String>? secrets,
    bool quiet = false,
  }) {
    final current = _entries[id];
    if (current == null) {
      return;
    }
    final next = change(current);
    _entries[id] = next;
    _weight += next.weight - current.weight;
    _keepSecrets(id, secrets);
    _trim();
    if (quiet) {
      _changedQuietly();
    } else {
      _changed();
    }
  }

  /// Remembers that [request] (any object) belongs to entry [id].
  void link(Object request, int id) => _links[request] = id;

  /// The entry [request] was linked to, if it is still in the log.
  int? linkOf(Object request) {
    final id = _links[request];
    return id != null && _entries.containsKey(id) ? id : null;
  }

  /// Registers work that will still change entries (a body being decoded off
  /// the main isolate), so [settled] can wait for it.
  void track(Future<void> work) {
    // Settled means finished, not succeeded: a failed job must not make an
    // export throw.
    final done = work.then<void>((_) {}, onError: (Object _) {});
    _pending.add(done);
    unawaited(done.whenComplete(() => _pending.remove(done)));
  }

  /// Completes when everything registered with [track] has finished.
  Future<void> get settled async {
    while (_pending.isNotEmpty) {
      await Future.wait(_pending.toList());
    }
  }

  /// Empties the log.
  void clear() {
    _entries.clear();
    _plain.clear();
    _errors.clear();
    _secrets.clear();
    _secretWeight.clear();
    _weight = 0;
    _dropped = 0;
    _changed();
  }

  /// Stops notifying. Writing stays possible.
  void dispose() {
    _quietTimer?.cancel();
    unawaited(_changes.close());
  }

  Queue<int> _ring(LogEntry entry) =>
      entry is AppEvent &&
          (entry.kind == DevEventKind.error ||
              entry.kind == DevEventKind.failure)
      ? _errors
      : _plain;

  void _keepSecrets(int id, Map<String, String>? added) {
    if (added == null || added.isEmpty) {
      return;
    }
    final held = _secrets.putIfAbsent(id, () => {});
    final before = _secretWeight[id] ?? 0;
    held.addAll(added);
    var size = 0;
    held.forEach((mask, raw) => size += mask.length + raw.length);
    _secretWeight[id] = size;
    _weight += size - before;
  }

  void _trim() {
    while (_plain.length > maxEntries) {
      _evict(_plain.first);
    }
    while (_errors.length > maxErrorEntries) {
      _evict(_errors.first);
    }
    while (_weight > maxWeight && _entries.length > 1) {
      final oldest = _oldestNotNewest();
      if (oldest == null) {
        return;
      }
      _evict(oldest);
    }
  }

  int? _oldestNotNewest() {
    for (final ring in [_plain, _errors]) {
      if (ring.isNotEmpty && ring.first != lastId) {
        return ring.first;
      }
    }
    return null;
  }

  void _evict(int id) {
    final entry = _entries.remove(id);
    if (entry == null) {
      return;
    }
    _ring(entry).remove(id);
    _weight -= entry.weight + (_secretWeight.remove(id) ?? 0);
    _secrets.remove(id);
    _dropped++;
  }

  void _changed() {
    if (_microtaskPending || _changes.isClosed) {
      return;
    }
    _microtaskPending = true;
    scheduleMicrotask(() {
      _microtaskPending = false;
      _quietTimer?.cancel();
      _quietTimer = null;
      if (!_changes.isClosed) {
        _changes.add(null);
      }
    });
  }

  void _changedQuietly() {
    if (_quietTimer != null || _microtaskPending || _changes.isClosed) {
      return;
    }
    _quietTimer = Timer(quietDelay, () {
      _quietTimer = null;
      if (!_changes.isClosed) {
        _changes.add(null);
      }
    });
  }
}
