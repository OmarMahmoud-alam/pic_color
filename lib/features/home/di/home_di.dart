import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/home/data/repositories/gallery_repository_impl.dart';
import 'package:pic_color/features/home/data/repositories/home_repository_impl.dart';
import 'package:pic_color/features/home/data/repositories/recent_colors_repository_impl.dart';
import 'package:pic_color/features/home/domain/repositories/gallery_repository.dart';
import 'package:pic_color/features/home/domain/repositories/home_repository.dart';
import 'package:pic_color/features/home/domain/repositories/recent_colors_repository.dart';

class HomeDI {
  const HomeDI._();

  static void setup() {
    sl.registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(sl(), sl()),
    );
    sl.registerLazySingleton<GalleryRepository>(GalleryRepositoryImpl.new);
    sl.registerLazySingleton<RecentColorsRepository>(
      () => RecentColorsRepositoryImpl(sl(), sl(), sl()),
    );
  }
}
