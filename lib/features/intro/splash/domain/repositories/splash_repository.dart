import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';

/// Onboarding is local storage (no [ApiResult]); permissions ask the platform.
abstract class SplashRepository {
  Future<bool> isOnboardingSeen(SplashRequest request);

  /// Display over other apps and notifications are both granted.
  Future<ApiResult<bool>> hasRequiredPermissions(SplashRequest request);
}
