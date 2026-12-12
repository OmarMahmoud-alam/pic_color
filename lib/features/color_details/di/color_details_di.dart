import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/color_details/data/repositories/color_details_repository_impl.dart';
import 'package:pic_color/features/color_details/domain/repositories/color_details_repository.dart';

class ColorDetailsDI {
  const ColorDetailsDI._();

  static void setup() {
    sl.registerLazySingleton<ColorDetailsRepository>(
      () => ColorDetailsRepositoryImpl(sl(), sl()),
    );
  }
}
