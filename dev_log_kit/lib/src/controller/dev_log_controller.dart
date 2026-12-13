import 'dart:async';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';

import '../data/dev_log_persistence.dart';
import '../data/dev_log_sharer.dart';
import '../data/in_app_dev_log.dart';
import '../data/in_memory_dev_log_persistence.dart';
import '../data/system_dev_log_sharer.dart';
import '../domain/log_entry.dart';
import '../domain/log_store.dart';
import '../redaction/redactor.dart';
import '../redaction/secret_masks.dart';
import 'curl_command.dart';
import 'dev_log_export_result.dart';
import 'dev_log_filter.dart';
import 'dev_log_view.dart';
import 'dev_log_view_settings.dart';
import 'export_header.dart';
import 'log_exporter.dart';
import 'log_format.dart';
import 'log_search_index.dart';
import 'log_session_info.dart';
import 'log_text.dart';

/// Everything the log's screens need, as plain listenables (use them with
/// `ListenableBuilder` / `ValueListenableBuilder`):
///
/// * [view] — the filtered, searched list, an immutable [DevLogView];
/// * [revealSecrets] — session-only switch that shows credentials in full;
/// * [unseenProblems] — the bubble's badge.
///
/// The controller owns no widgets and is not a `ChangeNotifier`. Call
/// [dispose] when the screens are gone for good.
final class DevLogController {
  /// Creates a controller over [log].
  DevLogController({
    required this.log,
    required this._sessionInfo,
    DevLogSharer? sharer,
    DevLogPersistence? persistence,
    this.searchDebounce = const Duration(milliseconds: 200),
    this.exporter = const LogExporter(),
    this._tempRoot,
    DateTime Function()? clock,
  }) : sharer = sharer ?? const SystemDevLogSharer(),
       persistence = persistence ?? InMemoryDevLogPersistence(),
       _clock = clock ?? DateTime.now {
    _changes = store.changes.listen((_) => _refresh());
    _refresh();
  }

  /// The log the app records into.
  final InAppDevLog log;

  /// The system share sheet (a fake in tests).
  final DevLogSharer sharer;

  /// Where settings such as the bubble's place are kept.
  final DevLogPersistence persistence;

  /// How long a search text waits for the next keystroke.
  final Duration searchDebounce;

  /// Writes export files.
  final LogExporter exporter;

  final LogSessionInfo Function() _sessionInfo;
  final Directory? _tempRoot;
  final DateTime Function() _clock;
  final LogSearchIndex _index = LogSearchIndex();
  final ValueNotifier<DevLogView> _view = ValueNotifier(DevLogView.empty);
  final ValueNotifier<int> _unseen = ValueNotifier(0);
  final Set<int> _seenProblems = {};
  late final StreamSubscription<void> _changes;
  Timer? _debounce;
  DevLogFilter _filter = DevLogFilter.all;
  String _query = '';

  /// Shows credentials in full while true. Session only: a new controller
  /// starts false, and nothing writes it anywhere. Read at export time too.
  final ValueNotifier<bool> revealSecrets = ValueNotifier(false);

  /// How the tester wants the log drawn; change it with [updateSettings].
  late final ValueNotifier<DevLogViewSettings> settings = ValueNotifier(
    DevLogViewSettings.decode(loadSetting(DevLogPersistence.viewKey)),
  );

  /// Applies [next] at once and keeps it.
  void updateSettings(DevLogViewSettings next) {
    settings.value = next;
    unawaited(saveSetting(DevLogPersistence.viewKey, next.encode()));
  }

  /// The entries.
  DevLogStore get store => log.store;

  /// What is masked.
  Redactor get redactor => log.redactor;

  /// The filtered, searched list, newest first.
  ValueListenable<DevLogView> get view => _view;

  /// Problems the tester has not seen: those not present at the last
  /// [markAllSeen], including a call that was fine then and failed since.
  ValueListenable<int> get unseenProblems => _unseen;

  /// Chooses what the list shows. Takes effect at once.
  void setFilter(DevLogFilter filter) {
    _filter = filter;
    _refresh();
  }

  /// Searches for [text] once the tester has paused for [searchDebounce].
  void setSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      _query = text.trim();
      _refresh();
    });
  }

  /// The tester opened the log: every problem so far counts as seen.
  void markAllSeen() {
    for (final e in store.snapshot()) {
      if (e.isProblem) {
        _seenProblems.add(e.id);
      }
    }
    _refresh();
  }

  /// Empties the log.
  void clear() {
    _seenProblems.clear();
    store.clear();
  }

  void _refresh() {
    final all = store.snapshot();
    final shown = <LogEntry>[];
    var unseen = 0;
    final present = <int>{};
    for (var i = all.length - 1; i >= 0; i--) {
      final e = all[i];
      present.add(e.id);
      if (_index.matches(e, _filter, _query)) {
        shown.add(e);
      }
      if (e.isProblem && !_seenProblems.contains(e.id)) {
        unseen++;
      }
    }
    _seenProblems.retainAll(present);
    _unseen.value = unseen;
    _view.value = DevLogView(
      filter: _filter,
      query: _query,
      entries: List.unmodifiable(shown),
      total: all.length,
    );
  }

  // --------------------------------------------------------------- reveal

  /// [maskedText] (any text taken from [entry]) with credentials shown in
  /// full when [revealSecrets] is on, as it is otherwise. The one path every
  /// screen uses for text that came out of an entry.
  String shown(LogEntry entry, String maskedText) => revealSecrets.value
      ? SecretMasks.reveal(maskedText, store.secretsOf(entry.id))
      : maskedText;

  /// One entry as text, credentials per the switch.
  String entryText(LogEntry entry) => shown(entry, LogText.entry(entry));

  /// One call as a curl command, credentials per the switch.
  String curl(ApiCall call) => CurlCommand.of(
    call,
    secrets: revealSecrets.value ? store.secretsOf(call.id) : const {},
  );

  // ---------------------------------------------------------------- session

  /// The build and backend this log belongs to. Its `apiBaseUrl` is not
  /// masked: show [backendUrl] instead.
  LogSessionInfo get session => _sessionInfo();

  /// The backend URL with credentials masked (shown in full when
  /// [revealSecrets] is on), as the exported file prints it.
  String get backendUrl {
    final scrubber = redactor.scrubber();
    final masked = scrubber.url(session.apiBaseUrl);
    return revealSecrets.value
        ? SecretMasks.reveal(masked, scrubber.secrets)
        : masked;
  }

  /// The clock the log uses (a fixed one in tests): "3 min ago" is measured
  /// against it.
  DateTime now() => _clock();

  // -------------------------------------------------------------- settings

  /// A saved setting, or null. A failing store is treated as empty.
  String? loadSetting(String key) {
    try {
      return persistence.get(key);
    } on Exception {
      return null;
    }
  }

  /// Saves a setting. A failing store is ignored: a bubble that forgets its
  /// place is not worth an error.
  Future<void> saveSetting(String key, String value) async {
    try {
      await persistence.set(key, value);
    } on Exception {
      // See above.
    }
  }

  // ---------------------------------------------------------------- export

  /// Shares the log as a text file: all of it, or with [filtered] only what
  /// the list shows. Credentials are written in full only when
  /// [revealSecrets] is on at this moment. The file is real, in a temporary
  /// folder made for it, and the folder is deleted when the share sheet is
  /// done (or failed). Throws what the sharer throws.
  Future<DevLogExportResult> export({
    bool filtered = false,
    Rect? origin,
  }) async {
    await store.settled;
    final revealed = revealSecrets.value;
    final entries = filtered ? _view.value.entries : store.snapshot();
    final info = _sessionInfo();
    final at = _clock();
    final fileName = 'developer-log-${LogFormat.fileStamp(at)}.txt';
    final scrubber = redactor.scrubber();
    final backend = scrubber.url(info.apiBaseUrl);
    final notes = [for (final note in info.notes) scrubber.text(note)];
    String unmasked(String text) =>
        revealed ? SecretMasks.reveal(text, scrubber.secrets) : text;
    final written = await exporter.write(
      root: _tempRoot ?? Directory.systemTemp,
      fileName: fileName,
      entries: entries,
      render: (e) => revealed
          ? SecretMasks.reveal(LogText.entry(e), store.secretsOf(e.id))
          : LogText.entry(e),
      header: (counts) => ExportHeader.build(
        info: info,
        apiBaseUrl: unmasked(backend),
        notes: [for (final note in notes) unmasked(note)],
        at: at,
        included: counts.included,
        calls: counts.calls,
        problems: counts.problems,
        omitted: counts.omitted,
        dropped: store.dropped,
        revealed: revealed,
        maxBytes: exporter.maxBytes,
      ),
    );
    try {
      await sharer.shareFile(
        path: written.file.path,
        fileName: fileName,
        origin: origin,
      );
    } finally {
      await _delete(written.directory);
    }
    return DevLogExportResult(
      fileName: fileName,
      entries: written.counts.included,
      omitted: written.counts.omitted,
      bytes: written.bytes,
      revealed: revealed,
    );
  }

  Future<void> _delete(Directory directory) async {
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // The system clears its temporary folder anyway.
    }
  }

  /// Stops listening and releases the notifiers. The store stays usable.
  void dispose() {
    _debounce?.cancel();
    unawaited(_changes.cancel());
    _view.dispose();
    _unseen.dispose();
    revealSecrets.dispose();
    settings.dispose();
  }
}
