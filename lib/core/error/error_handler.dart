import 'package:flutter/services.dart';

import 'package:pic_color/core/network/api_result.dart';
import 'failure.dart';

/// Converts raw exceptions into typed [Failure]s. The app has no backend, so
/// the failures that matter come from the platform channels.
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
    if (error is PlatformException) return PlatformFailure.fromCode(error.code);
    return const UnknownFailure();
  }
}
