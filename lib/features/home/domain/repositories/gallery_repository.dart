import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/home/data/models/requests/gallery_requests.dart';

abstract class GalleryRepository {
  /// The photo as a frame the inspector can work on; null when cancelled.
  Future<ApiResult<CapturedScreen?>> pick(PickGalleryImageRequest request);
}
