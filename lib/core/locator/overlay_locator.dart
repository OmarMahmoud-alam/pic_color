import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/library/library_locator.dart';
import 'package:pic_color/core/settings/settings_locator.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/core/platform/platform.dart';
import 'package:pic_color/core/theme/app_theme_controller.dart';
import 'package:pic_color/features/inspector/di/inspector_di.dart';
import 'package:pic_color/features/overlay_bubble/di/overlay_bubble_di.dart';
import 'package:pic_color/translate/app_locale.dart';

/// DI for the overlay engine (`overlayMain`). It runs in its own isolate, so
/// this `sl` is a separate container from the app's: platform channels,
/// storage, locale and theme only. No network, no session.
class OverlayLocator {
  const OverlayLocator._();

  static Future<void> init() async {
    sl.registerSingleton<LocalStorage>(await LocalStorage.ensureInitialized());
    sl.registerSingleton<AppLocaleController>(
      await AppLocaleController.restore(),
    );
    sl.registerSingleton<AppThemeController>(
      await AppThemeController.restore(),
    );
    await LibraryLocator.register();
    SettingsLocator.register();
    sl.registerLazySingleton<OverlayWindow>(() => MethodChannelOverlayWindow());
    sl.registerLazySingleton<ScreenCaptureService>(
      () => const MethodChannelScreenCaptureService(),
    );
    sl.registerLazySingleton<OverlayBridge>(() => MethodChannelOverlayBridge());

    OverlayBubbleDI.setup();
    InspectorDI.setup();
  }
}
