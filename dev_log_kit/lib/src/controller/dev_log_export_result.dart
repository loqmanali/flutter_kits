/// What an export put into the file that was shared.
final class DevLogExportResult {
  /// Creates a result.
  const DevLogExportResult({
    required this.fileName,
    required this.entries,
    required this.omitted,
    required this.bytes,
    required this.revealed,
  });

  /// Name the file was shared under.
  final String fileName;

  /// Entries in the file.
  final int entries;

  /// Older entries left out because of the size cap (0 when none).
  final int omitted;

  /// Size of the file, in bytes.
  final int bytes;

  /// True when credentials were written in full (the switch was on).
  final bool revealed;
}
