import 'dart:io';

import '../capture/content_type.dart';
import '../domain/log_entry.dart';

/// The numbers of one export.
typedef ExportCounts = ({int included, int omitted, int calls, int problems});

/// A written export: the temporary folder it lives in, and what is in it.
final class LogExportFile {
  /// Creates the description of a written file.
  const LogExportFile({
    required this.directory,
    required this.file,
    required this.counts,
    required this.bytes,
  });

  /// The folder made for this export; delete it when the share is done.
  final Directory directory;

  /// The text file inside it.
  final File file;

  /// What went in.
  final ExportCounts counts;

  /// Size of the file in bytes.
  final int bytes;
}

/// Writes a log as a UTF-8 text file in a temporary folder. The text is made
/// one entry at a time (never one string of the whole log) and the file has
/// a size cap: when the log is larger, the newest entries are kept and the
/// header says how many older ones were left out.
final class LogExporter {
  /// Creates an exporter with a cap of [maxBytes] for the entries.
  const LogExporter({this.maxBytes = 8 * 1024 * 1024})
    : assert(maxBytes > 0, 'maxBytes must be positive');

  /// Cap on the entry text of one file, in UTF-8 bytes.
  final int maxBytes;

  static const _rule =
      '------------------------------------------------------------';

  /// Writes [entries] (any order) to `<new folder in [root]>/[fileName]`.
  /// [render] gives the text of one entry; [header] the first lines, once
  /// the counts are known.
  Future<LogExportFile> write({
    required Directory root,
    required String fileName,
    required List<LogEntry> entries,
    required String Function(LogEntry entry) render,
    required String Function(ExportCounts counts) header,
  }) async {
    final ordered = [...entries]..sort((a, b) => a.id.compareTo(b.id));
    // Newest first, until the cap: the end of a log is what a report is about.
    final chunks = <String>[];
    var budget = maxBytes;
    var calls = 0;
    var problems = 0;
    for (final e in ordered.reversed) {
      final chunk = '$_rule\n${render(e)}\n';
      final size = ContentType.utf8Length(chunk);
      if (chunks.isNotEmpty && size > budget) {
        break;
      }
      budget -= size;
      chunks.add(chunk);
      calls += e is ApiCall ? 1 : 0;
      problems += e.isProblem ? 1 : 0;
    }
    final counts = (
      included: chunks.length,
      omitted: ordered.length - chunks.length,
      calls: calls,
      problems: problems,
    );
    final directory = await root.createTemp('dev_log_');
    try {
      final file = File('${directory.path}/$fileName');
      final sink = file.openWrite();
      try {
        sink.write(header(counts));
        chunks.reversed.forEach(sink.write);
        sink.write('$_rule\n');
      } finally {
        await sink.close();
      }
      return LogExportFile(
        directory: directory,
        file: file,
        counts: counts,
        bytes: await file.length(),
      );
    } on Object {
      // Nothing was handed over: the folder must not stay behind.
      await directory.delete(recursive: true);
      rethrow;
    }
  }
}
