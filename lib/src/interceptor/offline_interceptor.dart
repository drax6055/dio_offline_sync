import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../model/offline_request.dart';
import '../storage/offline_storage.dart';
import '../utils/network_checker.dart';

/// Intercepts network errors to queue requests when offline.
class OfflineInterceptor extends Interceptor {
  final OfflineStorage storage;
  final NetworkChecker networkChecker;
  final Uuid _uuid = const Uuid();

  OfflineInterceptor({required this.storage, required this.networkChecker});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Skip if this is a sync retry request to prevent loops
    if (err.requestOptions.extra['offline_sync_retry'] == true) {
      return handler.next(err);
    }

    // Check if error is related to connection
    final isConnectionError =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.unknown;

    // Must NOT intercept server errors (4xx / 5xx)
    if (err.response != null || !isConnectionError) {
      return handler.next(err);
    }

    // Check if device is actually offline
    bool isConnected = await networkChecker.isConnected;
    if (isConnected) {
      // Device is online but request failed (e.g. server down).
      // We do NOT queue in this case, enabling standard error handling.
      return handler.next(err);
    }

    try {
      final requestOptions = err.requestOptions;

      // Skip if data is FormData (not supported for simple JSON serialization)
      if (requestOptions.data.runtimeType.toString().contains('FormData')) {
        return handler.next(err);
      }

      final offlineRequest = OfflineRequest(
        id: _uuid.v4(),
        method: requestOptions.method,
        url: requestOptions.uri.toString(),
        headers: requestOptions.headers,
        body: requestOptions.data,
        contentType: requestOptions.contentType,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      await storage.save(offlineRequest);

      // Return a fake 202 Accepted response
      final placeholderResponse = Response(
        requestOptions: requestOptions,
        statusCode: 202,
        statusMessage: 'Accepted for offline sync',
        data: {'offline': true, 'message': 'Request queued for offline sync'},
      );

      return handler.resolve(placeholderResponse);
    } catch (e) {
      // Fallback if serialization or storage fails
      return handler.next(err);
    }
  }
}
