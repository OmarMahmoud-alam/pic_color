import 'api_request_options.dart';

/// Turns the raw JSON payload into a model. Passed to every verb so the data
/// source stays declarative: `get(path, parser: HomeResponse.fromJson)`.
typedef ApiParser<T> = T Function(dynamic data);

/// Interface-based HTTP access. Data sources depend on this abstraction,
/// never on Dio directly.
///
/// Every verb:
/// - returns the unwrapped `result` payload (see `DioConsumer`) run through
///   [ApiParser] when given, otherwise the raw `dynamic`;
/// - takes [queryParameters] (appended to the URL) and [options] for
///   headers, timeouts, cancellation, progress and envelope control;
/// - throws (`ApiException` / `DioException`) on failure — repositories
///   convert that into `ApiResult.failure` via `ErrorHandler`.
abstract class ApiConsumer {
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  Future<T> post<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  Future<T> put<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  Future<T> patch<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  Future<T> delete<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  /// Multipart upload. [files] are sent under their own field names
  /// (`ApiFile(path, field: 'avatar')`); [fields] are plain form fields sent
  /// alongside. Track progress with `options.onSendProgress`.
  Future<T> uploadFiles<T>(
    String path, {
    required List<ApiFile> files,
    Map<String, dynamic>? fields,
    Map<String, dynamic>? queryParameters,
    ApiParser<T>? parser,
    ApiRequestOptions? options,
  });

  /// Streams a remote file to [savePath]. Track progress with
  /// `options.onReceiveProgress`; cancel with `options.cancelToken`.
  Future<void> download(
    String urlOrPath,
    String savePath, {
    Map<String, dynamic>? queryParameters,
    ApiRequestOptions? options,
  });
}
