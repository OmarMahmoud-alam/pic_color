import 'package:pic_color/core/cache/secure_storage.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/intro/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:pic_color/features/intro/onboarding/data/data_sources/onboarding_local_data_source_impl.dart';
import 'package:pic_color/features/intro/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:pic_color/features/intro/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingDI {
  const OnboardingDI._();

  static void setup() {
    sl.registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sl<SecureStorage>()),
    );
    sl.registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    );
  }
}
