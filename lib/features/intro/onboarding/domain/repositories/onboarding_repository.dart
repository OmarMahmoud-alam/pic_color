import 'package:pic_color/features/intro/onboarding/data/models/requests/onboarding_request.dart';

/// Local storage only, so no [ApiResult]; splash reads the flag.
abstract class OnboardingRepository {
  Future<void> completeOnboarding(OnboardingRequest request);
}
