import 'package:vasool_os/core/services/app_logger.dart';

/// Wraps a single API call with consistent start/success/failure logging at
/// the business-operation level (e.g. `"CreateCustomer"`, `"GetSettings"`)
/// — distinct from `ErrorInterceptor`'s generic per-HTTP-request diagnostic
/// dump (URL/headers/body/status), so a failure reads as "CreateCustomer
/// failed: <reason>" in the log and is easy to find, no matter which
/// screen or service triggered it. See `SafeAppLogger` for why these now
/// reliably reach the console in every build mode, not just debug.
Future<T> logApiCall<T>(
  AppLogger logger,
  String operation,
  Future<T> Function() action, {
  Map<String, Object?> context = const <String, Object?>{},
}) async {
  logger.debug('$operation requested', context);
  try {
    final T result = await action();
    logger.debug('$operation succeeded', context);
    return result;
  } on Object catch (error, stackTrace) {
    logger.error(
      '$operation failed',
      error: error,
      stackTrace: stackTrace,
      context: context,
    );
    rethrow;
  }
}
