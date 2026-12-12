import 'package:pic_color/features/intro/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:pic_color/features/intro/onboarding/data/models/requests/onboarding_request.dart';
import 'package:pic_color/features/intro/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<void> completeOnboarding(OnboardingRequest request) =>
      _localDataSource.completeOnboarding();
}
