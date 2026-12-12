import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';

abstract class SplashRepository {
  /// Display over other apps and notifications are both granted.
  Future<ApiResult<bool>> hasRequiredPermissions(SplashRequest request);
}
