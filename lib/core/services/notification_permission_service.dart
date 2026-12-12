import 'package:permission_handler/permission_handler.dart';

/// Wraps the OS-level notification permission. The only place
/// `permission_handler` is touched — callers depend on this abstraction.
///
/// Neither Android nor iOS lets an app flip its own notification permission
/// in-app, so there is no "toggle" here — only a status read and a hop to
/// the system settings screen where the user makes the actual change.
abstract class NotificationPermissionService {
  /// Whether the OS currently grants this app permission to show
  /// notifications.
  Future<bool> isGranted();

  /// Shows the system prompt (Android 13+); true when granted afterwards.
  Future<bool> request();

  /// True once the user denied twice: the system no longer shows the prompt,
  /// so only the settings screen can grant it.
  Future<bool> isPermanentlyDenied();

  /// Opens this app's page in the OS settings app, where the user grants or
  /// revokes notification permission.
  Future<void> openSettings();
}

class NotificationPermissionServiceImpl
    implements NotificationPermissionService {
  @override
  Future<bool> isGranted() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  @override
  Future<bool> request() async =>
      (await Permission.notification.request()).isGranted;

  @override
  Future<bool> isPermanentlyDenied() =>
      Permission.notification.isPermanentlyDenied;

  @override
  Future<void> openSettings() => openAppSettings();
}
