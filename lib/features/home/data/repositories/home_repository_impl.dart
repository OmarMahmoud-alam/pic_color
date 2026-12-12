import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/platform/overlay_status.dart';
import 'package:pic_color/core/services/required_permissions.dart';
import 'package:pic_color/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._bridge, this._permissions);

  final OverlayBridge _bridge;
  final RequiredPermissions _permissions;

  @override
  Stream<OverlayStatus> get statusChanges => _bridge.statusChanges;

  @override
  Future<ApiResult<OverlayStatus>> status() =>
      ErrorHandler.guard(_bridge.status);

  @override
  Future<ApiResult<bool>> hasRequiredPermissions() =>
      ErrorHandler.guard(_permissions.areGranted);

  @override
  Future<ApiResult<bool>> start() => ErrorHandler.guard(() async {
    if (!await _permissions.areGranted()) return false;
    return _bridge.start();
  });

  @override
  Future<ApiResult<void>> stop() => ErrorHandler.guard(_bridge.stop);
}
