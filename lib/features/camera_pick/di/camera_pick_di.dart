import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/camera_pick/data/repositories/camera_repository_impl.dart';
import 'package:pic_color/features/camera_pick/domain/repositories/camera_repository.dart';

class CameraPickDI {
  const CameraPickDI._();

  /// A factory: each camera screen owns its own camera.
  static void setup() {
    sl.registerFactory<CameraRepository>(CameraRepositoryImpl.new);
  }
}
