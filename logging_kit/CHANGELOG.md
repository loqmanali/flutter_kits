# Changelog

## 0.1.1

### Fixed

- Security: `HttpLogPolicy.defaultRedactKeys` listed only snake_case names, so camelCase secrets (`accessToken`, `refreshToken`, `newPassword`, `cardNumber`, ...) and `confirm_password` / `old_password` were logged in clear. Email and phone are still not redacted by default.
- A decoded Map/List body longer than `maxBodyChars` was logged as one raw, unredacted line. It is now redacted, pretty-printed and capped by `maxBodyLines`.
- Security: a String body longer than `maxBodyChars` was logged unredacted. String bodies are now redacted in full before they are cut (JSON by key, other text by `key=value` / `key: value` patterns); one over 200,000 characters is omitted.
- Logging a response whose body cannot be JSON-encoded no longer throws.
- `redactQueryString` no longer throws on a key that is not URL-decodable.

### Changed

- `HttpLogError.error` is now optional; leave it out to log only the summary line and body.
