import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'package:pic_color/core/cache/secure_storage.dart';
import 'package:pic_color/core/general/app_language.dart';
import 'package:pic_color/core/session/session_expiry_notifier.dart';
import 'api_constants.dart';
import 'api_consumer.dart';
import 'api_exception.dart';
import 'api_request_options.dart';
import 'retry_interceptor.dart';

/// [ApiConsumer] implementation backed by Dio.
///
/// Every response uses the API envelope
/// `{success, code, message, result, validation}`. This class centralizes
/// unwrapping it: callers only ever see the `result` payload on success, or
/// an [ApiException] (never a raw envelope Map) on failure — whether the
/// failure arrived as a non-2xx status or as `success: false` on a 2xx.
/// Pass `ApiRequestOptions(unwrapEnvelope: false)` for endpoints that do not
/// use the envelope.
class DioConsumer implements ApiConsumer {
  final Dio _dio;
  final SecureStorage _secureStorage;
  final SessionExpiryNotifier _sessionExpiryNotifier;
  final AppLanguage _appLanguage;
  static final Logger _logger = Logger('DioConsumer');

  DioConsumer({
    required Dio dio,
    required SecureStorage secureStorage,
    required SessionExpiryNotifier sessionExpiryNotifier,
    required AppLanguage appLanguage,
  }) : _dio = dio,
       _secureStorage = secureStorage,
       _sessionExpiryNotifier = sessionExpiryNotifier,
       _appLanguage = appLanguage {
    _dio.options
      ..baseUrl = ApiConstants.baseUrl
      ..connectTimeout = ApiConstants.connectTimeout
      ..receiveTimeout = ApiConstants.receiveTimeout
      ..headers = {'Accept': 'application/json'}
      // Non-2xx statuses still carry an envelope worth reading; letting them
      // through as responses (not exceptions) keeps one unwrap path.
      ..validateStatus = (_) => true;

    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onResponse: _onResponse),
    );
    _dio.interceptors.add(RetryInterceptor(_dio));

    // Debug-only: request headers carry the bearer token, so this must never
    // run in a release build.
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          compact: false,
          maxWidth: 120,
          logPrint: (object) => _logger.info(object.toString()),
        ),
      );
    }
  }

  // --- Interceptors ---------------------------------------------------------

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra[ApiRequestOptions.skipAuthKey] == true;
    if (!skipAuth && !options.headers.containsKey('Authorization')) {
      final token = await _secureStorage.getToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    // Per request rather than once on `options.headers`: the user can switch
    // language at any time, and the server localizes its messages from this
    // header alone.
    options.headers.putIfAbsent('Accept-Language', () => _appLanguage.code);

    final connectTimeout = options.extra['connectTimeout'];
    if (connectTimeout is Duration) options.connectTimeout = connectTimeout;

    handler.next(options);
  }

  /// The server rejected the cached token, so it is dead: drop it and let
  /// the app root send the user back to login. The response still
  /// propagates — the calling feature keeps showing its own failure.
  Future<void> _onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final isUnauthorized = response.statusCode == 401;
    if (isUnauthorized && !_isAuthEndpoint(response.requestOptions.path)) {
      await _secureStorage.clearSession();
      _sessionExpiryNotifier.notifyExpired();
    }
    handler.next(response);
  }

  /// The auth endpoints answer 401 for a wrong OTP or an unknown phone —
  /// that is a rejected *attempt*, not an expired session. Treating it as one
  /// would bounce the user off the OTP screen mid-flow.
  static bool _isAuthEndpoint(String path) {
    return path.endsWith(ApiConstants.login) ||
        path.endsWith(ApiConstants.loginResend) ||
        path.endsWith(ApiConstants.verify);
  }

  // --- Core -----------------------------------------------------------------

  /// Runs [request], unwraps the envelope, parses, and normalizes every
  /// failure path (bad HTTP status, or `success: false` on a 2xx) into an
  /// [ApiException]. Transport-level [DioException]s (timeouts, connection
  /// errors) are left untouched for `ErrorHandler` to classify by type.
  Future<T> _send<T>(
    Future<Response<dynamic>> Function() request, {
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) async {
    final response = await request();
    final payload = _unwrap(response, options?.unwrapEnvelope ?? true);
    if (parser != null) return parser(payload);
    return payload as T;
  }

  dynamic _unwrap(Response<dynamic> response, bool unwrapEnvelope) {
    final data = response.data;
    final status = response.statusCode ?? 0;
    final isSuccessStatus = status >= 200 && status < 300;

    if (unwrapEnvelope &&
        data is Map<String, dynamic> &&
        data.containsKey('success')) {
      if (data['success'] == true) return data['result'];
      throw ApiException.fromEnvelope(data, statusCode: status);
    }
    if (!isSuccessStatus) {
      throw ApiException(
        code: status,
        message: data is Map<String, dynamic>
            ? data['message'] as String?
            : null,
      );
    }
    return data;
  }

  dynamic _encodeBody(dynamic body, bool isFormData) {
    if (!isFormData || body == null) return body;
    if (body is FormData) return body;
    return FormData.fromMap(body as Map<String, dynamic>);
  }

  // --- Verbs ----------------------------------------------------------------

  @override
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) {
    return _send(
      () => _dio.get(
        path,
        queryParameters: queryParameters,
        options: options?.toDioOptions(),
        cancelToken: options?.cancelToken,
        onReceiveProgress: options?.onReceiveProgress,
      ),
      parser: parser,
      options: options,
    );
  }

  @override
  Future<T> post<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) {
    return _send(
      () => _dio.post(
        path,
        data: _encodeBody(body, isFormData),
        queryParameters: queryParameters,
        options: options?.toDioOptions(),
        cancelToken: options?.cancelToken,
        onSendProgress: options?.onSendProgress,
        onReceiveProgress: options?.onReceiveProgress,
      ),
      parser: parser,
      options: options,
    );
  }

  @override
  Future<T> put<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) {
    return _send(
      () => _dio.put(
        path,
        data: _encodeBody(body, isFormData),
        queryParameters: queryParameters,
        options: options?.toDioOptions(),
        cancelToken: options?.cancelToken,
        onSendProgress: options?.onSendProgress,
        onReceiveProgress: options?.onReceiveProgress,
      ),
      parser: parser,
      options: options,
    );
  }

  @override
  Future<T> patch<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) {
    return _send(
      () => _dio.patch(
        path,
        data: _encodeBody(body, isFormData),
        queryParameters: queryParameters,
        options: options?.toDioOptions(),
        cancelToken: options?.cancelToken,
        onSendProgress: options?.onSendProgress,
        onReceiveProgress: options?.onReceiveProgress,
      ),
      parser: parser,
      options: options,
    );
  }

  @override
  Future<T> delete<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) {
    return _send(
      () => _dio.delete(
        path,
        data: body,
        queryParameters: queryParameters,
        options: options?.toDioOptions(),
        cancelToken: options?.cancelToken,
      ),
      parser: parser,
      options: options,
    );
  }

  @override
  Future<T> uploadFiles<T>(
    String path, {
    required List<ApiFile> files,
    Map<String, dynamic>? fields,
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  }) async {
    final formData = FormData.fromMap(fields ?? const {});
    for (final file in files) {
      formData.files.add(
        MapEntry(
          file.field,
          await MultipartFile.fromFile(
            file.path,
            filename: file.filename ?? file.path.split(RegExp(r'[\\/]')).last,
          ),
        ),
      );
    }
    return post(
      path,
      body: formData,
      isFormData: true,
      queryParameters: queryParameters,
      parser: parser,
      options: options,
    );
  }

  @override
  Future<void> download(
    String urlOrPath,
    String savePath, {
    Map<String, dynamic>? queryParameters,
    ApiRequestOptions? options,
  }) async {
    final response = await _dio.download(
      urlOrPath,
      savePath,
      queryParameters: queryParameters,
      options: options?.toDioOptions(),
      cancelToken: options?.cancelToken,
      onReceiveProgress: options?.onReceiveProgress,
    );
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw ApiException(code: status, message: response.statusMessage);
    }
  }
}
