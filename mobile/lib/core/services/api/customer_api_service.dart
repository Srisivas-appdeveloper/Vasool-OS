import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class CustomerApiService {
  Future<List<Map<String, Object?>>> getCustomers({
    int page = 1,
    int pageSize = 100,
    String? search,
  });

  Future<Map<String, Object?>?> getCustomerById(String id);

  Future<Map<String, Object?>> createCustomer(Map<String, Object?> payload);

  Future<Map<String, Object?>> updateCustomer(
    String id,
    Map<String, Object?> payload,
  );

  Future<void> deleteCustomer(String id);
}

final class DioCustomerApiService implements CustomerApiService {
  DioCustomerApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<List<Map<String, Object?>>> getCustomers({
    int page = 1,
    int pageSize = 100,
    String? search,
  }) => logApiCall(
    _logger,
    'GetCustomers',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/customers',
        queryParameters: <String, Object?>{
          'page': page,
          'page_size': pageSize,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (response.data is List<Object?>) {
        return (response.data as List<Object?>)
            .whereType<Map<String, Object?>>()
            .toList();
      }
      if (response.data is Map<String, Object?>) {
        final Object? items = (response.data as Map<String, Object?>)['items'];
        if (items is List<Object?>) {
          return items.whereType<Map<String, Object?>>().toList();
        }
      }
      return <Map<String, Object?>>[];
    },
    context: <String, Object?>{'page': page, 'pageSize': pageSize},
  );

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) => logApiCall(
    _logger,
    'GetCustomerById',
    () async {
      final Response<Map<String, Object?>> response =
          await _client.get<Map<String, Object?>>('/customers/$id');
      return response.data;
    },
    context: <String, Object?>{'id': id},
  );

  @override
  Future<Map<String, Object?>> createCustomer(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'CreateCustomer',
    () async {
      final Response<Map<String, Object?>> response = await _client
          .post<Map<String, Object?>>('/customers', data: payload);
      return response.data ?? <String, Object?>{};
    },
  );

  @override
  Future<Map<String, Object?>> updateCustomer(
    String id,
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdateCustomer',
    () async {
      final Response<Map<String, Object?>> response = await _client
          .put<Map<String, Object?>>('/customers/$id', data: payload);
      return response.data ?? <String, Object?>{};
    },
    context: <String, Object?>{'id': id},
  );

  @override
  Future<void> deleteCustomer(String id) => logApiCall(
    _logger,
    'DeleteCustomer',
    () => _client.delete<void>('/customers/$id'),
    context: <String, Object?>{'id': id},
  );
}
