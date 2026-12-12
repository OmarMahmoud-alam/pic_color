/// Thrown when the API's `{success, code, message, result, validation}`
/// envelope reports a business-logic failure (`success: false`), whether it
/// arrives on a 2xx or a 4xx/5xx HTTP status. Carries the envelope's own
/// fields so [ErrorHandler] can map them without re-parsing the response
/// body a second time.
class ApiException implements Exception {
  /// The envelope's business code when present, otherwise the HTTP status.
  final int? code;
  final String? message;
  final Map<String, dynamic>? validation;

  const ApiException({this.code, this.message, this.validation});

  factory ApiException.fromEnvelope(
    Map<String, dynamic> envelope, {
    int? statusCode,
  }) {
    return ApiException(
      code: (envelope['code'] as num?)?.toInt() ?? statusCode,
      message: envelope['message'] as String?,
      validation:
          envelope['validation'] as Map<String, dynamic>? ??
          envelope['errors'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() => 'ApiException(code: $code, message: $message)';
}
