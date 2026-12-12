import 'package:dio/dio.dart';

/// Per-request knobs that every [ApiConsumer] verb accepts.
///
/// Everything is optional so the common call stays one line
/// (`get(ApiConstants.home)`); reach for these when a request needs a longer
/// timeout, an extra header, cancellation, or a body outside the envelope.
class ApiRequestOptions {
  const ApiRequestOptions({
    this.headers,
    this.connectTimeout,
    this.receiveTimeout,
    this.sendTimeout,
    this.cancelToken,
    this.onSendProgress,
    this.onReceiveProgress,
    this.contentType,
    this.responseType,
    this.unwrapEnvelope = true,
    this.extra,
  });

  /// Merged over the defaults (`Accept`, `Authorization`, `Accept-Language`).
  final Map<String, String>? headers;

  final Duration? connectTimeout;
  final Duration? receiveTimeout;
  final Duration? sendTimeout;

  /// Cancel from the cubit when the screen closes: `token.cancel()`.
  final CancelToken? cancelToken;

  final ProgressCallback? onSendProgress;
  final ProgressCallback? onReceiveProgress;

  final String? contentType;
  final ResponseType? responseType;

  /// `false` for endpoints that do not use the
  /// `{success, code, message, result}` envelope (third-party APIs, raw
  /// files): the body is returned as-is.
  final bool unwrapEnvelope;

  /// Free-form flags read by interceptors, e.g. `{'skipAuth': true}` to
  /// send a request without the bearer token.
  final Map<String, dynamic>? extra;

  Options toDioOptions() {
    return Options(
      headers: headers,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      contentType: contentType,
      responseType: responseType,
      extra: {
        ...?extra,
        if (connectTimeout != null) _connectTimeoutKey: connectTimeout,
      },
    );
  }

  /// Dio's [Options] has no per-request connect timeout; the consumer reads
  /// this from `extra` and applies it in `onRequest`.
  static const String _connectTimeoutKey = 'connectTimeout';
  static const String skipAuthKey = 'skipAuth';
}

/// A local file to upload, with the multipart field name the API expects.
class ApiFile {
  const ApiFile(this.path, {this.field = 'file', this.filename});

  final String path;
  final String field;
  final String? filename;
}
