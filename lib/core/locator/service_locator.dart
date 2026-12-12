import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/cache/secure_storage.dart';
import 'package:pic_color/core/config/app_config_service.dart';
import 'package:pic_color/core/config/app_update_checker.dart';
import 'package:pic_color/core/general/app_language.dart';
import 'package:pic_color/core/library/library_locator.dart';
import 'package:pic_color/core/settings/settings_locator.dart';
import 'package:pic_color/core/network/api_consumer.dart';
import 'package:pic_color/core/network/dio_consumer.dart';
import 'package:pic_color/core/platform/platform.dart';
import 'package:pic_color/core/services/media_picker_service.dart';
import 'package:pic_color/core/services/notification_permission_service.dart';
import 'package:pic_color/core/services/required_permissions.dart';
import 'package:pic_color/core/session/session_expiry_notifier.dart';
import 'package:pic_color/core/theme/app_theme_controller.dart';
import 'package:pic_color/translate/app_locale.dart';
import 'package:pic_color/features/home/di/home_di.dart';
import 'package:pic_color/features/library/di/library_di.dart';
import 'package:pic_color/features/settings/di/settings_di.dart';
import 'package:pic_color/features/color_details/di/color_details_di.dart';
import 'package:pic_color/features/collections/di/collections_di.dart';
import 'package:pic_color/features/export/di/export_di.dart';
import 'package:pic_color/features/inspector/di/inspector_di.dart';
import 'package:pic_color/features/camera_pick/di/camera_pick_di.dart';
import 'package:pic_color/features/theme_diff/di/theme_diff_di.dart';
import 'package:pic_color/features/intro/onboarding/di/onboarding_di.dart';
import 'package:pic_color/features/intro/splash/di/splash_di.dart';
import 'package:pic_color/features/permissions/di/permissions_di.dart';

// Location is switched off — see the DISABLED header in
// core/services/location_service.dart.
// import 'package:pic_color/core/services/geocoding_service.dart';
// import 'package:pic_color/core/services/location_service.dart';
// import 'package:pic_color/core/services/location_tracking_service.dart';

final GetIt sl = GetIt.instance;

/// Registers every core service, then delegates to each feature's own DI
/// setup.
///
/// Adding a feature = one import + one `FeatureDI.setup()` line below.
class ServiceLocator {
  const ServiceLocator._();

  static Future<void> init() async {
    await _registerCore();

    SplashDI.setup();
    OnboardingDI.setup();
    HomeDI.setup();
    PermissionsDI.setup();
    LibraryDI.setup();
    SettingsDI.setup();
    ColorDetailsDI.setup();
    ExportDI.setup();
    CollectionsDI.setup();
    ThemeDiffDI.setup();
    CameraPickDI.setup();
    // The inspector, for gallery photos (F27).
    InspectorDI.setup();
  }

  static Future<void> _registerCore() async {
    // Awaited and registered as a ready instance, not lazily: its whole point
    // is that reads are synchronous afterwards (see [LocalStorage]).
    sl.registerSingleton<LocalStorage>(await LocalStorage.ensureInitialized());
    // Restored (not lazily created) so the first frame already draws in the
    // language the user chose last time.
    sl.registerSingleton<AppLocaleController>(
      await AppLocaleController.restore(),
    );
    sl.registerSingleton<AppThemeController>(
      await AppThemeController.restore(),
    );
    await LibraryLocator.register();
    SettingsLocator.register();
    sl.registerLazySingleton<Dio>(() => Dio());
    sl.registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    );
    sl.registerLazySingleton<SecureStorage>(() => SecureStorage(sl()));
    // Registered before [ApiConsumer], which reads it on every request.
    sl.registerLazySingleton<AppLanguage>(() => AppLanguage());
    sl.registerLazySingleton<SessionExpiryNotifier>(
      () => SessionExpiryNotifier(),
    );
    sl.registerLazySingleton<ApiConsumer>(
      () => DioConsumer(
        dio: sl(),
        secureStorage: sl(),
        sessionExpiryNotifier: sl(),
        appLanguage: sl(),
      ),
    );
    sl.registerLazySingleton<AppConfigService>(
      () => AppConfigServiceImpl(sl()),
    );
    sl.registerLazySingleton<AppUpdateChecker>(
      () => AppUpdateChecker(sl(), sl()),
    );
    sl.registerLazySingleton<OverlayBridge>(() => MethodChannelOverlayBridge());
    sl.registerLazySingleton<OverlayWindow>(() => const AppWindow());
    sl.registerLazySingleton<LibraryWidgetSync>(
      () => LibraryWidgetSync(sl(), sl())..start(),
    );
    sl.registerLazySingleton<ScreenCaptureService>(
      () => const NoScreenCapture(),
    );
    sl.registerLazySingleton<MediaPickerService>(
      () => MediaPickerServiceImpl(),
    );
    sl.registerLazySingleton<NotificationPermissionService>(
      () => NotificationPermissionServiceImpl(),
    );
    sl.registerLazySingleton<RequiredPermissions>(
      () => RequiredPermissions(sl(), sl()),
    );

    // Location — DISABLED. Uncomment with the files named above.
    // sl.registerLazySingleton<LocationService>(() => LocationServiceImpl());
    // sl.registerLazySingleton<GeocodingService>(() => GeocodingServiceImpl());
    // sl.registerLazySingleton<LocationTrackingService>(
    //   () => LocationTrackingServiceImpl(
    //     locationService: sl(),
    //     appConfigService: sl(),
    //     apiConsumer: sl(),
    //   ),
    // );
  }
}
