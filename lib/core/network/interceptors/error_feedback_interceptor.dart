import 'package:dio/dio.dart';

import '../../widgets/app_feedback.dart';
import '../api_exception.dart';

/// Shows the server's reason whenever a write (vote, save, accept, ...) is
/// rejected, so no action fails silently.
class ErrorFeedbackInterceptor extends Interceptor {
  /// These screens already show their own error.
  bool _handledElsewhere(RequestOptions request) =>
      request.method == 'GET' ||
      request.path == '/questions' ||
      request.path.startsWith('/users/update-profile') ||
      request.path.startsWith('/devices/');

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    if (!_handledElsewhere(response.requestOptions) &&
        data is Map &&
        data['succeeded'] == false) {
      showAppError('${data['message'] ?? 'Request failed.'}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // 401 is dealt with by the auth interceptor.
    if (!_handledElsewhere(err.requestOptions) &&
        err.response?.statusCode != 401) {
      showAppError(mapDioException(err).userMessage);
    }
    handler.next(err);
  }
}
