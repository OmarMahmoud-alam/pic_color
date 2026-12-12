import 'package:pic_color/core/config/env.dart';

/// Endpoint paths. The host comes from `.env` (`BASE_URL`) via [Env] —
/// `flutter run --dart-define-from-file=.env`. Plain-HTTP hosts work in
/// debug/profile builds only — release builds forbid cleartext.
///
/// Every endpoint is a `static const String` (or a `static String fn(id)` for
/// parameterised paths) grouped by feature. Data sources are the only place
/// these are read.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = Env.baseUrl;
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Auth
  static const String login = 'api/v1/login';
  static const String loginResend = 'api/v1/login/resend';
  static const String verify = 'api/v1/verify';

  // App/boot config (runtime tunables read by [AppConfigService])
  static const String appInit = 'api/v1/init';

  // Home
  static const String home = 'api/v1/home';

  // Push
  static const String notifications = 'api/v1/notification';

  // Permissions
  static const String permissions = 'api/v1/permissions';

  // Overlay Bubble
  static const String overlayBubble = 'api/v1/overlay-bubble';

  // Inspector
  static const String inspector = 'api/v1/inspector';

  // Location — DISABLED with core/services/location_tracking_service.dart.
  // static const String meLocation = 'api/v1/me/location';
}
