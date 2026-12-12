import 'package:pic_color/core/cache/secure_storage.dart';
import 'onboarding_local_data_source.dart';

class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  OnboardingLocalDataSourceImpl(this._secureStorage);

  final SecureStorage _secureStorage;

  @override
  Future<void> completeOnboarding() => _secureStorage.saveOnboardingSeen();
}
