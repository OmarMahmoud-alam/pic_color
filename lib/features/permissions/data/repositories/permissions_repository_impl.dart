import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/services/notification_permission_service.dart';
import 'package:pic_color/features/permissions/data/data_sources/permissions_local_data_source.dart';
import 'package:pic_color/features/permissions/data/models/permission_step.dart';
import 'package:pic_color/features/permissions/domain/repositories/permissions_repository.dart';

class PermissionsRepositoryImpl implements PermissionsRepository {
  PermissionsRepositoryImpl(this._bridge, this._notifications, this._local);

  final OverlayBridge _bridge;
  final NotificationPermissionService _notifications;
  final PermissionsLocalDataSource _local;

  @override
  bool get completedOnce => _local.isCompleted();

  @override
  Future<ApiResult<List<PermissionStep>>> loadSteps() =>
      ErrorHandler.guard(() async {
        final overlay = await _bridge.canDrawOverlays();
        final notifications = await _notifications.isGranted();
        final usage = await _bridge.hasUsageAccess();
        return [
          PermissionStep(
            kind: PermissionKind.overlay,
            isRequired: true,
            isGranted: overlay,
          ),
          PermissionStep(
            kind: PermissionKind.notifications,
            isRequired: true,
            isGranted: notifications,
          ),
          PermissionStep(
            kind: PermissionKind.usageAccess,
            isRequired: false,
            isGranted: usage,
          ),
        ];
      });

  @override
  Future<ApiResult<void>> allow(PermissionKind kind) =>
      ErrorHandler.guard(() async {
        switch (kind) {
          case PermissionKind.overlay:
            await _bridge.openOverlaySettings();
          case PermissionKind.usageAccess:
            await _bridge.openUsageAccessSettings();
          case PermissionKind.notifications:
            // After two denials the prompt never shows again.
            if (await _notifications.isPermanentlyDenied()) {
              await _notifications.openSettings();
            } else {
              await _notifications.request();
            }
        }
      });

  @override
  Future<ApiResult<bool>> startBubble() => ErrorHandler.guard(() async {
    final started = await _bridge.start();
    if (started) await _local.markCompleted();
    return started;
  });
}
