import 'package:pic_color/core/platform/photo_frame.dart';

/// Starts the back camera. With [ask], asks for the permission first;
/// without, only checks it (back from the system settings).
class OpenCameraRequest {
  const OpenCameraRequest({this.ask = true});

  final bool ask;
}

/// Takes a photo and fits it into a screen-sized frame.
class FreezeCameraRequest {
  const FreezeCameraRequest(this.frame);

  final PhotoFrameRequest frame;
}

/// Releases the camera (leaving the screen, the app in the background).
class CloseCameraRequest {
  const CloseCameraRequest();
}

/// The app's system settings page, to grant a denied permission.
class OpenCameraSettingsRequest {
  const OpenCameraSettingsRequest();
}
