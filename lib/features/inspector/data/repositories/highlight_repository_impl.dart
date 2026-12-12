import 'dart:async';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/data/models/requests/highlight_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/mask_field.dart';
import 'package:pic_color/features/inspector/domain/repositories/highlight_repository.dart';

class HighlightRepositoryImpl implements HighlightRepository {
  /// Fine enough for thin text, small enough to redraw on every slider step.
  static const int sampleSide = 540;

  @override
  Future<ApiResult<MaskField>> build(BuildMaskRequest request) =>
      ErrorHandler.guard(() async {
        final small = request.frame.downscaled(sampleSide);
        final target = request.target;
        final distances = await Isolate.run(
          () => ColorMask.distances(
            MaskFieldRequest(frame: small, target: target),
          ),
        );
        return MaskField(
          distances: distances,
          width: small.width,
          height: small.height,
        );
      });

  @override
  Future<ApiResult<ui.Image>> render(RenderMaskRequest request) =>
      ErrorHandler.guard(() {
        final field = request.field;
        final pixels = ColorMask.overlay(field.distances, request.threshold);
        final completer = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          pixels,
          field.width,
          field.height,
          ui.PixelFormat.rgba8888,
          completer.complete,
        );
        return completer.future;
      });
}
