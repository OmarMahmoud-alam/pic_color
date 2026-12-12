import 'package:pic_color/core/cache/secure_storage.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/intro/splash/data/data_sources/splash_local_data_source.dart';
import 'package:pic_color/features/intro/splash/data/data_sources/splash_local_data_source_impl.dart';
import 'package:pic_color/features/intro/splash/data/repositories/splash_repository_impl.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';
import 'package:pic_color/features/intro/splash/domain/use_cases/get_start_destination_use_case.dart';

class SplashDI {
  const SplashDI._();

  static void setup() {
    sl.registerLazySingleton<SplashLocalDataSource>(
      () => SplashLocalDataSourceImpl(sl<SecureStorage>()),
    );
    sl.registerLazySingleton<SplashRepository>(
      () => SplashRepositoryImpl(sl(), sl()),
    );
    sl.registerLazySingleton<GetStartDestinationUseCase>(
      () => GetStartDestinationUseCase(sl()),
    );
  }
}
