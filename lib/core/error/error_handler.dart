import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import 'package:pic_color/core/network/api_exception.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'failure.dart';

/// Converts raw exceptions (mainly [DioException]s and [ApiException]s)
/// into typed [Failure]s.
class ErrorHandler {
  const ErrorHandler._();

  /// Runs [call] and wraps its outcome in an [ApiResult] — the one repository `try/catch`.
  static Future<ApiResult<T>> guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } catch (error) {
      return ApiResult.failure(handleException(error));
    }
  }

  static Failure handleException(Object error) {
    if (error is ApiException) return _fromApiException(error);
    if (error is DioException) return handleDioException(error);
    if (error is PlatformException) return PlatformFailure.fromCode(error.code);
    return const UnknownFailure();
  }

  /// Maps the API envelope's own `code`/`message`/`validation` — used for
  /// both non-2xx responses and `success: false` on a 2xx. Prefers the
  /// server's own (already-localized, per `Accept-Language`) [message] over
  /// the local translation-key defaults.
  static Failure _fromApiException(ApiException exception) {
    final message = exception.message;
    switch (exception.code) {
      case 401:
        return AuthFailure(message ?? 'errors.unauthorized');
      case 403:
        return PermissionFailure(message ?? 'errors.forbidden');
      case 422:
        return ValidationFailure(
          exception.validation,
          message ?? 'errors.validation',
        );
      default:
        final code = exception.code;
        if (code != null && code >= 500) {
          return ServerFailure(message ?? 'errors.server');
        }
        return UnknownFailure(message ?? 'errors.unknown');
    }
  }

  static Failure handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure('errors.timeout');
      case DioExceptionType.connectionError:
        return const NoInternetFailure();
      case DioExceptionType.cancel:
        return const UnknownFailure('errors.cancelled');
      case DioExceptionType.badResponse:
        return _fromStatusCode(exception.response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownFailure();
    }
  }

  static Failure _fromStatusCode(Response? response) {
    final statusCode = response?.statusCode;
    switch (statusCode) {
      case 401:
        return const AuthFailure();
      case 403:
        return const PermissionFailure();
      case 422:
        final data = response?.data;
        final errors = data is Map<String, dynamic>
            ? data['errors'] as Map<String, dynamic>?
            : null;
        return ValidationFailure(errors);
      default:
        if (statusCode != null && statusCode >= 500) {
          return const ServerFailure();
        }
        return const UnknownFailure();
    }
  }
}
