import 'package:dalleni/core/error/failure.dart';
import 'package:dalleni/core/network/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _error(int? status, Object? body, [DioExceptionType? type]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type ?? DioExceptionType.badResponse,
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  test('uses the server message for non-400 statuses', () {
    final result = mapDioException(
      _error(401, {'message': 'Invalid credentials', 'errorsBag': {}}),
    );
    expect(result.userMessage, 'Invalid credentials');
    expect(result.statusCode, 401);
  });

  test('prefers the first field error', () {
    final result = mapDioException(
      _error(400, {
        'message': 'Validation failed',
        'errorsBag': {
          'Title': ['Title is required'],
        },
      }),
    );
    expect(result.userMessage, 'Title is required');
    expect(result.getFieldError('title'), 'Title is required');
  });

  test('explains a lost connection', () {
    final result = mapDioException(
      _error(null, null, DioExceptionType.connectionError),
    );
    expect(result.userMessage, 'No internet connection.');
  });

  test('errorText reads Failure messages', () {
    expect(errorText(const ServerFailure('boom')), 'boom');
  });
}
