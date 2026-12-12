import 'package:flutter/services.dart';

import 'captured_screen.dart';
import 'platform_channels.dart';

/// Overlay engine only: hides the bubble, grabs one frame, shows it again.
/// Throws [PlatformException] with a [PlatformErrorCodes] code.
abstract class ScreenCaptureService {
  Future<CapturedScreen> capture();

  /// Closes the gate timing (FR-024) once the frozen frame is on screen.
  Future<void> reportFrozenShown();
}

class MethodChannelScreenCaptureService implements ScreenCaptureService {
  const MethodChannelScreenCaptureService({
    MethodChannel channel = const MethodChannel(PlatformChannels.capture),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<CapturedScreen> capture() async {
    final reply = await _channel.invokeMapMethod<Object?, Object?>('capture');
    if (reply == null) {
      throw PlatformException(code: PlatformErrorCodes.captureFailed);
    }
    return CapturedScreen.fromMap(reply);
  }

  @override
  Future<void> reportFrozenShown() =>
      _channel.invokeMethod<void>('reportFrozenShown');
}
