import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';

/// Tools mode (F21 gradient, F22 ruler). Both read the full frame.
abstract class ToolsRepository {
  Future<ApiResult<DetectedGradient>> gradient(GradientRequest request);

  /// The bounds of the flat-colored element under a point.
  Future<ApiResult<PixelRect>> region(RegionRequest request);
}
