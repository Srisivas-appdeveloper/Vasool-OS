import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class SettingsApiService {
  Future<Map<String, Object?>> getSettings();

  Future<Map<String, Object?>> updateProfile(Map<String, Object?> payload);

  Future<Map<String, Object?>> updateBusinessProfile(
    Map<String, Object?> payload,
  );

  Future<Map<String, Object?>> updatePreferences(
    Map<String, Object?> payload,
  );
}

final class DioSettingsApiService implements SettingsApiService {
  DioSettingsApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<Map<String, Object?>> getSettings() => logApiCall(
    _logger,
    'GetSettings',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/settings',
      );
      return _payload(response.data);
    },
  );

  @override
  Future<Map<String, Object?>> updateProfile(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdateProfile',
    () async {
      final Response<Map<String, Object?>> response = await _client
          .put<Map<String, Object?>>('/settings/profile', data: payload);
      return response.data ?? <String, Object?>{};
    },
  );

  @override
  Future<Map<String, Object?>> updateBusinessProfile(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdateBusinessProfile',
    () async {
      final Response<Map<String, Object?>> response = await _client
          .put<Map<String, Object?>>('/settings/business', data: payload);
      return response.data ?? <String, Object?>{};
    },
  );

  @override
  Future<Map<String, Object?>> updatePreferences(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdatePreferences',
    () async {
      final Response<Map<String, Object?>> response = await _client
          .put<Map<String, Object?>>('/settings/preferences', data: payload);
      return response.data ?? <String, Object?>{};
    },
  );

  /// Every real endpoint wraps its body in `{"data": ..., "request_id": ...}`
  /// ([ApiResponse] on the backend) — unwrap it the same way
  /// `ApiAuthenticationRemoteDataSource._payload` does, since there is no
  /// global response interceptor doing this for every call site.
  Map<String, Object?> _payload(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Expected a settings object.');
    }
    final Object? nested = value['data'];
    if (nested == null) {
      return value;
    }
    if (nested is! Map<String, Object?>) {
      throw const FormatException('Expected data to be an object.');
    }
    return nested;
  }
}
