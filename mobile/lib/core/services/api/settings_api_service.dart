import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';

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
  DioSettingsApiService(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, Object?>> getSettings() async {
    final Response<Map<String, Object?>> response =
        await _client.get<Map<String, Object?>>('/settings');
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updateProfile(
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.put<Map<String, Object?>>('/settings/profile', data: payload);
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updateBusinessProfile(
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.put<Map<String, Object?>>(
      '/settings/business',
      data: payload,
    );
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updatePreferences(
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.put<Map<String, Object?>>(
      '/settings/preferences',
      data: payload,
    );
    return response.data ?? <String, Object?>{};
  }
}
