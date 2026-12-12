import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';
import 'package:pic_color/features/intro/splash/domain/use_cases/get_start_destination_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSplashRepository implements SplashRepository {
  _FakeSplashRepository({
    required this.onboardingSeen,
    this.permissionsGranted = true,
    this.permissionsFail = false,
  });

  final bool onboardingSeen;
  final bool permissionsGranted;
  final bool permissionsFail;
  int reads = 0;

  @override
  Future<ApiResult<bool>> hasRequiredPermissions(SplashRequest request) async =>
      permissionsFail
      ? const ApiResult.failure(PlatformFailure())
      : ApiResult.success(permissionsGranted);

  @override
  Future<bool> isOnboardingSeen(SplashRequest request) async {
    reads++;
    return onboardingSeen;
  }
}

void main() {
  group('GetStartDestinationUseCase', () {
    test('goes straight to home while onboarding is off', () async {
      final repository = _FakeSplashRepository(onboardingSeen: false);
      final destination = await GetStartDestinationUseCase(repository)(
        const SplashRequest(),
      );
      expect(destination, StartDestination.home);
      expect(repository.reads, 0);
    });

    test('first launch goes to onboarding when it is on', () async {
      final destination = await GetStartDestinationUseCase(
        _FakeSplashRepository(onboardingSeen: false),
        onboardingEnabled: true,
      )(const SplashRequest());
      expect(destination, StartDestination.onboarding);
    });

    test('onboarding seen goes to home', () async {
      final destination = await GetStartDestinationUseCase(
        _FakeSplashRepository(onboardingSeen: true),
        onboardingEnabled: true,
      )(const SplashRequest());
      expect(destination, StartDestination.home);
    });

    test('a missing required permission goes to permissions', () async {
      final destination = await GetStartDestinationUseCase(
        _FakeSplashRepository(onboardingSeen: true, permissionsGranted: false),
        onboardingEnabled: true,
      )(const SplashRequest());
      expect(destination, StartDestination.permissions);
    });

    test('permissions win over the default home', () async {
      final destination = await GetStartDestinationUseCase(
        _FakeSplashRepository(onboardingSeen: false, permissionsGranted: false),
      )(const SplashRequest());
      expect(destination, StartDestination.permissions);
    });

    test('a platform error reading permissions goes to permissions', () async {
      final destination = await GetStartDestinationUseCase(
        _FakeSplashRepository(onboardingSeen: true, permissionsFail: true),
      )(const SplashRequest());
      expect(destination, StartDestination.permissions);
    });
  });
}
