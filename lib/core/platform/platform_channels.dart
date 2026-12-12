/// Channel names shared with the Kotlin side (`docs/DATA.md` §4).
abstract final class PlatformChannels {
  static const String overlay = 'pic_color/overlay';
  static const String capture = 'pic_color/capture';
  static const String window = 'pic_color/window';
  static const String inspect = 'pic_color/inspect';
}

/// `PlatformException.code` values the native side may throw.
abstract final class PlatformErrorCodes {
  static const String permissionDenied = 'PERMISSION_DENIED';
  static const String notRunning = 'NOT_RUNNING';
  static const String captureFailed = 'CAPTURE_FAILED';
  static const String serviceDisabled = 'SERVICE_DISABLED';
}
