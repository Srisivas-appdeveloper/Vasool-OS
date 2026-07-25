import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';

abstract interface class AuthApiService {
  Future<Map<String, Object?>> login({
    required String identifier,
    required String password,
  });

  Future<Map<String, Object?>> refresh({required String refreshToken});

  Future<void> logout();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

final class DioAuthApiService implements AuthApiService {
  DioAuthApiService(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, Object?>> login({
    required String identifier,
    required String password,
  }) async {
    final Response<Map<String, Object?>> response =
        await _client.post<Map<String, Object?>>(
      '/auth/login',
      data: <String, Object?>{
        'identifier': identifier,
        'password': password,
      },
      authenticated: false,
    );
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> refresh({required String refreshToken}) async {
    final Response<Map<String, Object?>> response =
        await _client.post<Map<String, Object?>>(
      '/auth/refresh',
      data: <String, Object?>{
        'refresh_token': refreshToken,
      },
      authenticated: false,
    );
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<void> logout() async {
    await _client.post<void>('/auth/logout');
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.post<void>(
      '/auth/change-password',
      data: <String, Object?>{
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }
}
