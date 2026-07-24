import 'package:logger/logger.dart';

abstract interface class AppLogger {
  void debug(String message, [Map<String, Object?> context]);

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context,
  });

  void info(String message, [Map<String, Object?> context]);

  void warning(String message, [Map<String, Object?> context]);
}

final class SafeAppLogger implements AppLogger {
  SafeAppLogger({Logger? logger})
    : _logger =
          logger ??
          Logger(printer: SimplePrinter(colors: false, printTime: true));

  static const Set<String> _sensitiveKeys = <String>{
    'accessToken',
    'authorization',
    'password',
    'refreshToken',
    'token',
  };

  final Logger _logger;

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {
    _logger.d(_format(message, context));
  }

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {
    _logger.e(_format(message, context), error: error, stackTrace: stackTrace);
  }

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {
    _logger.i(_format(message, context));
  }

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {
    _logger.w(_format(message, context));
  }

  String _format(String message, Map<String, Object?> context) {
    if (context.isEmpty) {
      return message;
    }
    final Map<String, Object?> redacted = context.map(
      (String key, Object? value) =>
          MapEntry(key, _sensitiveKeys.contains(key) ? '<redacted>' : value),
    );
    return '$message | $redacted';
  }
}
