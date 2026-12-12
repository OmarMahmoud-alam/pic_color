import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/theme_diff/data/repositories/theme_diff_repository_impl.dart';
import 'package:pic_color/features/theme_diff/domain/repositories/theme_diff_repository.dart';

class ThemeDiffDI {
  const ThemeDiffDI._();

  static void setup() {
    sl.registerLazySingleton<ThemeDiffRepository>(
      () => ThemeDiffRepositoryImpl(sl()),
    );
  }
}
