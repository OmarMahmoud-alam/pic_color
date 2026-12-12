import 'package:get_it/get_it.dart';

import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/library/library_locator.dart';
import 'package:pic_color/core/settings/settings_locator.dart';
import 'package:pic_color/core/platform/platform.dart';
import 'package:pic_color/core/services/notification_permission_service.dart';
import 'package:pic_color/core/services/required_permissions.dart';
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
import 'package:pic_color/features/intro/splash/di/splash_di.dart';
import 'package:pic_color/features/permissions/di/permissions_di.dart';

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
    sl.registerLazySingleton<OverlayBridge>(() => MethodChannelOverlayBridge());
    sl.registerLazySingleton<OverlayWindow>(() => const AppWindow());
    sl.registerLazySingleton<LibraryWidgetSync>(
      () => LibraryWidgetSync(sl(), sl())..start(),
    );
    sl.registerLazySingleton<ScreenCaptureService>(
      () => const NoScreenCapture(),
    );
    sl.registerLazySingleton<NotificationPermissionService>(
      () => NotificationPermissionServiceImpl(),
    );
    sl.registerLazySingleton<RequiredPermissions>(
      () => RequiredPermissions(sl(), sl()),
    );
  }
}
