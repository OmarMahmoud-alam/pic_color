import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';
import 'package:pic_color/features/intro/splash/domain/use_cases/get_start_destination_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSplashRepository implements SplashRepository {
  _FakeSplashRepository({
    this.permissionsGranted = true,
    this.permissionsFail = false,
  });

  final bool permissionsGranted;
  final bool permissionsFail;

  @override
  Future<ApiResult<bool>> hasRequiredPermissions(SplashRequest request) async =>
      permissionsFail
      ? const ApiResult.failure(PlatformFailure())
      : ApiResult.success(permissionsGranted);
}

void main() {
  group('GetStartDestinationUseCase', () {
    Future<StartDestination> start(_FakeSplashRepository repository) =>
        GetStartDestinationUseCase(repository)(const SplashRequest());

    test('every permission granted goes to home', () async {
      expect(await start(_FakeSplashRepository()), StartDestination.home);
    });

    test('a missing required permission goes to permissions', () async {
      expect(
        await start(_FakeSplashRepository(permissionsGranted: false)),
        StartDestination.permissions,
      );
    });

    test('a platform error reading permissions goes to permissions', () async {
      expect(
        await start(_FakeSplashRepository(permissionsFail: true)),
        StartDestination.permissions,
      );
    });
  });
}
