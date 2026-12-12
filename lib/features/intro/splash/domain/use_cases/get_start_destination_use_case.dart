import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';

/// Presentation maps it to a route, so the domain never imports the router.
enum StartDestination { onboarding, permissions, home }

/// There is no sign-in. A missing required permission always wins: the
/// bubble cannot run without it (FR-018, FR-021). The intro carousel is off;
/// pass `onboardingEnabled: true` to show it once.
class GetStartDestinationUseCase {
  GetStartDestinationUseCase(
    this._repository, {
    this.onboardingEnabled = false,
  });

  final SplashRepository _repository;
  final bool onboardingEnabled;

  Future<StartDestination> call(SplashRequest request) async {
    final permissions = await _repository.hasRequiredPermissions(request);
    // A platform error counts as missing: the permissions screen re-reads it.
    final granted = permissions.fold(
      onSuccess: (granted) => granted,
      onFailure: (_) => false,
    );
    if (!granted) {
      return StartDestination.permissions;
    }
    if (!onboardingEnabled) return StartDestination.home;
    final onboardingSeen = await _repository.isOnboardingSeen(request);
    return onboardingSeen ? StartDestination.home : StartDestination.onboarding;
  }
}
