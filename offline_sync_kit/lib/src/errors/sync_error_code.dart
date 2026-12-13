/// `errors.code` values the kit reacts to.
enum SyncErrorCode {
  syncDisabled('sync_disabled'),
  forbidden('forbidden'),
  invalidCursor('invalid_cursor'),
  cursorExpired('cursor_expired'),
  resetRequired('reset_required'),
  unsupportedContract('unsupported_contract');

  const SyncErrorCode(this.wire);

  final String wire;

  /// Unknown or null -> null.
  static SyncErrorCode? tryParse(String? wire) {
    for (final code in values) {
      if (code.wire == wire) return code;
    }
    return null;
  }
}
