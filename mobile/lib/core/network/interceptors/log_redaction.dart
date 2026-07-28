/// Shared redaction for anything the networking layer writes to logs
/// ([LoggingInterceptor], [ErrorInterceptor]) — request/response headers and
/// bodies can legitimately contain secrets (passwords, tokens, PINs), so
/// every diagnostic log line must run through this before it's emitted,
/// including in debug builds.
abstract final class LogRedaction {
  static const Set<String> _sensitiveKeys = <String>{
    'accesstoken',
    'authorization',
    'confirmpassword',
    'cookie',
    'mpin',
    'newpassword',
    'password',
    'pin',
    'refreshtoken',
    'set-cookie',
    'token',
    'x-api-key',
  };

  static const int _maxBodyLength = 2000;

  /// Redacts sensitive key/value pairs from a header or JSON-body map.
  /// Recurses into nested maps and lists so a password nested a level deep
  /// (e.g. inside a `data` wrapper) is still caught.
  static Object? redact(Object? value) {
    if (value is Map) {
      return value.map(
        (Object? key, Object? nested) => MapEntry(
          key,
          _sensitiveKeys.contains(key.toString().toLowerCase())
              ? '<redacted>'
              : redact(nested),
        ),
      );
    }
    if (value is List) {
      return value.map(redact).toList();
    }
    return value;
  }

  /// Renders a possibly-large/binary request or response body into a
  /// log-safe, size-capped string after redaction.
  static String describeBody(Object? body) {
    if (body == null) {
      return '<empty>';
    }
    final Object? safe = redact(body);
    final String rendered = safe.toString();
    if (rendered.length <= _maxBodyLength) {
      return rendered;
    }
    return '${rendered.substring(0, _maxBodyLength)}… <truncated ${rendered.length - _maxBodyLength} chars>';
  }
}
