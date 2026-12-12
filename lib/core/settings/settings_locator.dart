import 'package:pic_color/core/locator/service_locator.dart';
import 'color_format_local_data_source.dart';
import 'color_format_local_data_source_impl.dart';
import 'settings_local_data_source.dart';
import 'settings_local_data_source_impl.dart';

/// Settings read by both engines (docs/DATA.md §3). Call after
/// `LocalStorage` is registered.
abstract final class SettingsLocator {
  static void register() {
    sl.registerLazySingleton<ColorFormatLocalDataSource>(
      () => ColorFormatLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl()),
    );
  }
}
