import 'package:camera/camera.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/camera_pick/data/models/requests/camera_requests.dart';

/// The camera mode (F26). One per screen: it owns the camera while open.
abstract class CameraRepository {
  /// A [PermissionFailure] when the user refuses the camera.
  Future<ApiResult<CameraController>> open(OpenCameraRequest request);

  /// The color under the reticle (the frame's center), about 8 times a
  /// second while the preview runs.
  Stream<ArgbColor> get liveColors;

  /// The photo is read, then its file is deleted: only the frame in memory
  /// stays, as with a screen capture.
  Future<ApiResult<CapturedScreen>> freeze(FreezeCameraRequest request);

  Future<ApiResult<void>> close(CloseCameraRequest request);

  Future<ApiResult<void>> openSettings(OpenCameraSettingsRequest request);

  /// Ends [liveColors]; the repository is not used after this.
  Future<void> dispose();
}
