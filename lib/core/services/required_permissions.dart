import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/services/notification_permission_service.dart';

/// The two permissions the bubble cannot run without (FR-020): display over
/// other apps and notifications. Below Android 13 notifications report
/// granted, so only the overlay counts there.
class RequiredPermissions {
  RequiredPermissions(this._bridge, this._notifications);

  final OverlayBridge _bridge;
  final NotificationPermissionService _notifications;

  Future<bool> areGranted() async =>
      await _bridge.canDrawOverlays() && await _notifications.isGranted();
}
