import 'dart:isolate';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/domain/repositories/tools_repository.dart';

class ToolsRepositoryImpl implements ToolsRepository {
  const ToolsRepositoryImpl();

  @override
  Future<ApiResult<DetectedGradient>> gradient(GradientRequest request) =>
      ErrorHandler.guard(
        () => Isolate.run(() => GradientDetector.detect(request)),
      );

  /// A flood fill can touch every pixel, so it runs off the UI thread.
  @override
  Future<ApiResult<PixelRect>> region(RegionRequest request) =>
      ErrorHandler.guard(() => Isolate.run(() => RegionBounds.find(request)));
}
