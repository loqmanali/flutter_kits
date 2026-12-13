import 'log_format.dart';
import 'log_session_info.dart';

/// The first lines of a shared log: what it was recorded on, what is in it,
/// and what the reader must know before forwarding it.
abstract final class ExportHeader {
  /// The header text. [apiBaseUrl] and [notes] are already masked (or
  /// revealed).
  /// [included] entries are in the file, [omitted] had to stay out because
  /// of the size cap, [dropped] had already left the log when it filled up.
  static String build({
    required LogSessionInfo info,
    required String apiBaseUrl,
    required List<String> notes,
    required DateTime at,
    required int included,
    required int calls,
    required int problems,
    required int omitted,
    required int dropped,
    required bool revealed,
    required int maxBytes,
  }) {
    final b = StringBuffer()
      ..writeln('${info.appName} developer log')
      ..writeln('Exported: ${LogFormat.stamp(at)}')
      ..writeln(
        'App: ${info.version}${info.build.isEmpty ? '' : ' (${info.build})'}'
        '${info.flavor.isEmpty ? '' : ', flavor ${info.flavor}'}'
        ', ${info.platform}'
        '${info.language.isEmpty ? '' : ', language ${info.language}'}',
      )
      ..writeln('Backend: $apiBaseUrl');
    notes.forEach(b.writeln);
    b
      ..writeln(
        'Entries: $included (calls: $calls, problems: $problems)'
        '${dropped > 0 ? '; older entries that left the log: $dropped' : ''}',
      )
      ..writeln(
        revealed
            ? 'Credentials (tokens, passwords, one-time codes, cookies) are '
                  'IN THIS FILE in full: the tester switched them on. Do not '
                  'forward it outside the project team.'
            : 'Credentials (tokens, passwords, one-time codes, cookies, '
                  'signed link values) are masked («redacted …»). Everything '
                  'else the app handled is shown as it was, personal data of '
                  'the test account included: keep it inside the project '
                  'team.',
      )
      ..writeln(
        'The app wrote this file to the device\'s temporary folder for the '
        'share sheet and deletes its own copy when the sheet closes; the '
        'system may keep a copy in its share cache until the next share.',
      );
    if (omitted > 0) {
      b.writeln(
        'TRUNCATED: the size limit of ${LogFormat.size(maxBytes)} left out '
        'the $omitted oldest entries; the newest $included are here.',
      );
    }
    return b.toString();
  }
}
