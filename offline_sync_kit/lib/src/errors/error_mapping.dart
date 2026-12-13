import 'package:offline_sync_kit/src/errors/sync_error_code.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/transport/sync_transport.dart';

/// Maps a non-success answer to its typed exception, status first and
/// `errors.code` second, exactly as the golden `err_*.json` files show.
SyncException mapSyncError(SyncHttpResponse response) {
  final body = response.body;
  final errors = body is Map<String, Object?> ? body['errors'] : null;
  final rawCode = errors is Map<String, Object?> ? errors['code'] : null;
  final code = SyncErrorCode.tryParse(rawCode is String ? rawCode : null);
  final said = body is Map<String, Object?> ? body['message'] : null;
  final message = said is String && said.isNotEmpty
      ? said
      : 'HTTP ${response.status}';

  switch (response.status) {
    case 426:
      return SyncContractUnsupported(message);
    case 423:
      return SyncDisabled(message);
    case 403:
      return SyncForbidden(message);
    case 401:
      return SyncUnauthorized(message);
    case 409 when code == SyncErrorCode.resetRequired:
      final at = errors is Map<String, Object?> ? errors['reset_at'] : null;
      return SyncCursorReset(message, resetAt: at is int ? at : null);
    case 422
        when rawCode == null ||
            code == SyncErrorCode.cursorExpired ||
            code == SyncErrorCode.invalidCursor:
      // A code-less 422 is an older server rejecting the cursor.
      return SyncCursorExpired(message);
  }
  return SyncProtocolException(
    'unexpected answer: HTTP ${response.status} code ${rawCode ?? '-'}',
  );
}
