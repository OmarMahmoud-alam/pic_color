import 'package:dio/dio.dart';

/// Retries idempotent (`GET`) requests that failed for a transient reason:
/// a timeout, a dropped connection, or a 5xx.
///
/// 5xx arrive as responses, not errors, because [DioConsumer] accepts every
/// status (`validateStatus: (_) => true`) — so both hooks are needed.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = 2,
    this.baseDelay = const Duration(seconds: 1),
  });

  final Dio _dio;
  final int maxRetries;

  /// Doubled per attempt: 1s, 2s, …
  final Duration baseDelay;

  static const String _attemptKey = 'retryAttempt';

  static const Set<DioExceptionType> _transientErrors = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_transientErrors.contains(err.type) ||
        !_canRetry(err.requestOptions)) {
      return handler.next(err);
    }
    try {
      handler.resolve(await _retry(err.requestOptions));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final isServerError = (response.statusCode ?? 0) >= 500;
    if (!isServerError || !_canRetry(response.requestOptions)) {
      return handler.next(response);
    }
    try {
      handler.resolve(await _retry(response.requestOptions));
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  bool _canRetry(RequestOptions options) {
    return options.method == 'GET' &&
        _attemptOf(options) < maxRetries &&
        !(options.cancelToken?.isCancelled ?? false);
  }

  /// The retried request runs the whole interceptor chain again, so any
  /// further failure is retried from inside this call until attempts run out.
  Future<Response<dynamic>> _retry(RequestOptions options) async {
    final attempt = _attemptOf(options);
    await Future<void>.delayed(baseDelay * (1 << attempt));
    options.extra[_attemptKey] = attempt + 1;
    return _dio.fetch<dynamic>(options);
  }

  static int _attemptOf(RequestOptions options) =>
      options.extra[_attemptKey] as int? ?? 0;
}
