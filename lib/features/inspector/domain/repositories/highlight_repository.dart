import 'dart:ui' as ui;

import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/data/models/requests/highlight_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/mask_field.dart';

/// "Light up one color" (F11).
abstract class HighlightRepository {
  Future<ApiResult<MaskField>> build(BuildMaskRequest request);

  /// The caller owns the image and disposes it.
  Future<ApiResult<ui.Image>> render(RenderMaskRequest request);
}
