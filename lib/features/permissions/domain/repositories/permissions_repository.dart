import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/permissions/data/models/permission_step.dart';

abstract class PermissionsRepository {
  /// Every step with its current state, read from the system each time.
  Future<ApiResult<List<PermissionStep>>> loadSteps();

  /// Opens the system screen for [kind], or the prompt for notifications.
  /// The result is read again on resume, not here.
  Future<ApiResult<void>> allow(PermissionKind kind);

  /// Starts the bubble service; false when the service refused. A started
  /// bubble marks onboarding as completed.
  Future<ApiResult<bool>> startBubble();

  /// The bubble was started from this screen before, so a later visit only
  /// shows what was revoked (FR-021). Local storage only, so no [ApiResult].
  bool get completedOnce;
}
