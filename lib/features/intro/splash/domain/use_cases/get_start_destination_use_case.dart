import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';

/// Presentation maps it to a route, so the domain never imports the router.
enum StartDestination { permissions, home }

/// There is no sign-in and no intro carousel: the permissions screen is the
/// intro. A missing required permission always wins, because the bubble
/// cannot run without it (FR-018, FR-021).
class GetStartDestinationUseCase {
  GetStartDestinationUseCase(this._repository);

  final SplashRepository _repository;

  Future<StartDestination> call(SplashRequest request) async {
    final permissions = await _repository.hasRequiredPermissions(request);
    // A platform error counts as missing: the permissions screen re-reads it.
    final granted = permissions.fold(
      onSuccess: (granted) => granted,
      onFailure: (_) => false,
    );
    return granted ? StartDestination.home : StartDestination.permissions;
  }
}
