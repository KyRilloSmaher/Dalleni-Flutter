import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_exception.dart';
import 'dio_client.dart';

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.read(dioClientProvider)),
);

/// Thin wrapper over [Dio] that unwraps the backend envelope
/// `{statusCode, succeeded, message, errorsBag, data}`.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<Object?> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Object?> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  /// GET a list, accepting both a plain array and a paginated `{items: []}`.
  Future<List<T>> list<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? query,
  }) async {
    final data = await get(path, query: query);
    final raw = data is Map ? data['items'] : data;
    return (raw as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList();
  }

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      final envelope = response.data;
      if (envelope is Map<String, dynamic> &&
          envelope.containsKey('succeeded')) {
        if (envelope['succeeded'] != true) {
          throw ApiException(
            message: envelope['message']?.toString() ?? 'Request failed.',
            statusCode: response.statusCode,
          );
        }
        return envelope['data'];
      }
      return envelope;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
