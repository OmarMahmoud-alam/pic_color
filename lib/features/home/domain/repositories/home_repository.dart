import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_status.dart';

abstract class HomeRepository {
  Stream<OverlayStatus> get statusChanges;
  Future<ApiResult<OverlayStatus>> status();

  /// Display over other apps and notifications are both still granted
  /// (FR-021).
  Future<ApiResult<bool>> hasRequiredPermissions();

  /// False when a required permission is off; nothing is started then.
  Future<ApiResult<bool>> start();
  Future<ApiResult<void>> stop();
}
