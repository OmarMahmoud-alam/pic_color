import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pic_color/features/settings/domain/repositories/settings_repository.dart';

class SettingsDI {
  const SettingsDI._();

  static void setup() {
    sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl(), sl(), sl(), sl()),
    );
  }
}
