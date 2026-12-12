import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/services/required_permissions.dart';
import 'package:pic_color/features/intro/splash/data/data_sources/splash_local_data_source.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/repositories/splash_repository.dart';

class SplashRepositoryImpl implements SplashRepository {
  SplashRepositoryImpl(this._localDataSource, this._permissions);

  final SplashLocalDataSource _localDataSource;
  final RequiredPermissions _permissions;

  @override
  Future<bool> isOnboardingSeen(SplashRequest request) =>
      _localDataSource.isOnboardingSeen();

  @override
  Future<ApiResult<bool>> hasRequiredPermissions(SplashRequest request) =>
      ErrorHandler.guard(_permissions.areGranted);
}
