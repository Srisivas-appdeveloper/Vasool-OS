import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class CollectionApiService {
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  });

  Future<Map<String, Object?>?> getCollectionById(String id);

  Future<Map<String, Object?>> createCollection(Map<String, Object?> payload);

  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  );

  Future<Map<String, Object?>> recordPayment(
    String collectionId,
    Map<String, Object?> payload,
  );

  Future<void> deleteCollection(String id);
}

final class DioCollectionApiService implements CollectionApiService {
  DioCollectionApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  }) => logApiCall(
    _logger,
    'GetCollections',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/collections',
        queryParameters: <String, Object?>{
          'page': page,
          'page_size': pageSize,
          if (customerId != null && customerId.isNotEmpty)
            'customer_id': customerId,
          if (date != null && date.isNotEmpty) 'date': date,
        },
      );
      return _parseListResponse(response.data);
    },
    context: <String, Object?>{'page': page, 'pageSize': pageSize},
  );

  @override
  Future<Map<String, Object?>?> getCollectionById(String id) => logApiCall(
    _logger,
    'GetCollectionById',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/collections/$id',
      );
      return _unwrapEnvelope(response.data);
    },
    context: <String, Object?>{'id': id},
  );

  @override
  Future<Map<String, Object?>> createCollection(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'CreateCollection',
    () async {
      final Response<Object?> response = await _client.post<Object?>(
        '/collections',
        data: payload,
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
    },
  );

  @override
  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdateCollection',
    () async {
      final Response<Object?> response = await _client.put<Object?>(
        '/collections/$id',
        data: payload,
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
    },
    context: <String, Object?>{'id': id},
  );

  @override
  Future<Map<String, Object?>> recordPayment(
    String collectionId,
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'RecordPayment',
    () async {
      final Response<Object?> response = await _client.post<Object?>(
        '/collections/$collectionId/payments',
        data: payload,
      );
      return _unwrapEnvelope(response.data) ?? <String, Object?>{};
    },
    context: <String, Object?>{'collectionId': collectionId},
  );

  @override
  Future<void> deleteCollection(String id) => logApiCall(
    _logger,
    'DeleteCollection',
    () => _client.delete<void>('/collections/$id'),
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
