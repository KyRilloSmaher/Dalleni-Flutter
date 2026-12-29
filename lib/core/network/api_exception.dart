import 'package:dio/dio.dart';

import '../error/failure.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  /// Get validation error for a specific field (case-insensitive).
  String? getFieldError(String field) {
    for (final entry in (errors ?? const <String, List<String>>{}).entries) {
      if (entry.key.toLowerCase() == field.toLowerCase() &&
          entry.value.isNotEmpty) {
        return entry.value.first;
      }
    }
    return null;
  }

  /// Get the first validation error from the errors bag.
  String? get firstFieldError {
    for (final fieldErrors
        in (errors ?? const <String, List<String>>{}).values) {
      if (fieldErrors.isNotEmpty) return fieldErrors.first;
    }
    return null;
  }

  /// The most specific message that can be shown to a person.
  String get userMessage => firstFieldError ?? message;

  @override
  String toString() => userMessage;
}

/// Turns any [DioException] into an [ApiException] carrying the server's
/// envelope message, whatever the HTTP status.
ApiException mapDioException(DioException e) {
  final status = e.response?.statusCode;
  final data = e.response?.data;

  if (data is Map) {
    final bag = data['errorsBag'];
    final errors = bag is Map
        ? bag.map(
            (k, v) => MapEntry(
              k.toString(),
              v is List ? v.map((i) => i.toString()).toList() : <String>['$v'],
            ),
          )
        : null;
    final message = data['message']?.toString() ?? data['title']?.toString();
    if ((message != null && message.isNotEmpty) ||
        (errors != null && errors.isNotEmpty)) {
      return ApiException(
        message: message ?? '',
        statusCode: status,
        errors: errors,
      );
    }
  }

  final message = switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => 'The server took too long to respond.',
    DioExceptionType.connectionError => 'No internet connection.',
    _ => switch (status) {
      401 => 'Please sign in again.',
      403 => 'You do not have permission to do that.',
      404 => 'Not found.',
      _ => 'Something went wrong. Please try again.',
    },
  };
  return ApiException(message: message, statusCode: status);
}

/// Readable text for anything thrown by the data layer.
String errorText(Object error) => switch (error) {
  ApiException() => error.userMessage,
  Failure() => error.message,
  DioException() => mapDioException(error).userMessage,
  _ => 'Something went wrong. Please try again.',
};
