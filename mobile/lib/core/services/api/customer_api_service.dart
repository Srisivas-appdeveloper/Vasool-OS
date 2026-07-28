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

  Future<void> archiveCustomer(String id);

  Future<void> cascadeDeleteCustomer(String id);

  Future<Map<String, Object?>> restoreCustomer(String id);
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
      return _parseListResponse(response.data);
    },
    context: <String, Object?>{'page': page, 'pageSize': pageSize},
  );

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) => logApiCall(
    _logger,
    'GetCustomerById',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/customers/$id',
      );
      return _unwrapEnvelope(response.data);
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
      final Response<Object?> response = await _client.post<Object?>(
        '/customers',
        data: payload,
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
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
      final Response<Object?> response = await _client.put<Object?>(
        '/customers/$id',
        data: payload,
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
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

  @override
  Future<void> archiveCustomer(String id) => logApiCall(
    _logger,
    'ArchiveCustomer',
    () => _client.delete<void>(
      '/customers/$id',
      queryParameters: <String, Object?>{'mode': 'archive'},
    ),
    context: <String, Object?>{'id': id},
  );

  @override
  Future<void> cascadeDeleteCustomer(String id) => logApiCall(
    _logger,
    'CascadeDeleteCustomer',
    () => _client.delete<void>(
      '/customers/$id',
      queryParameters: <String, Object?>{'mode': 'cascade'},
    ),
    context: <String, Object?>{'id': id},
  );

  @override
  Future<Map<String, Object?>> restoreCustomer(String id) => logApiCall(
    _logger,
    'RestoreCustomer',
    () async {
      final Response<Object?> response = await _client.put<Object?>(
        '/customers/$id/restore',
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
    },
    context: <String, Object?>{'id': id},
  );

  /// The backend wraps every response in an envelope: `{"data": ...}`.
  /// Tolerates bare payloads too so the parser keeps working against older
  /// stubs or proxies that return the entity directly.
  static Map<String, Object?>? _unwrapEnvelope(Object? body) {
    if (body is! Map<String, Object?>) {
      return null;
    }
    final Object? data = body['data'];
    if (data is Map<String, Object?>) {
      return data;
    }
    return body.containsKey('data') ? null : body;
  }

  static List<Map<String, Object?>> _parseListResponse(Object? body) {
    Object? container = body;
    if (container is Map<String, Object?> && container.containsKey('data')) {
      container = container['data'];
    }
    if (container is List<Object?>) {
      return container.whereType<Map<String, Object?>>().toList();
    }
    if (container is Map<String, Object?>) {
      final Object? items = container['items'];
      if (items is List<Object?>) {
        return items.whereType<Map<String, Object?>>().toList();
      }
    }
    return <Map<String, Object?>>[];
  }
}
