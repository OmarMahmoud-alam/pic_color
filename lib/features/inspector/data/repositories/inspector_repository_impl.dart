import 'dart:async';
import 'dart:ui' as ui;

import 'package:pic_color/core/color/screen_frame.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'package:pic_color/core/platform/screen_capture_service.dart';
import 'package:pic_color/features/inspector/data/data_sources/inspector_mode_local_data_source.dart';
import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/domain/repositories/inspector_repository.dart';

class InspectorRepositoryImpl implements InspectorRepository {
  InspectorRepositoryImpl(this._capture, this._window, this._modes);

  final ScreenCaptureService _capture;
  final OverlayWindow _window;
  final InspectorModeLocalDataSource _modes;

  @override
  Stream<void> get configurationChanges => _window.configurationChanges;

  @override
  Future<ApiResult<ui.Image>> decode(ScreenFrame frame) =>
      ErrorHandler.guard(() {
        final completer = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          frame.rgba,
          frame.width,
          frame.height,
          ui.PixelFormat.rgba8888,
          completer.complete,
        );
        return completer.future;
      });

  @override
  Future<ApiResult<void>> reportFrozenShown() =>
      ErrorHandler.guard(_capture.reportFrozenShown);

  @override
  Future<ApiResult<InspectorMode>> startMode(ReadStartModeRequest request) =>
      ErrorHandler.guard(() async => _modes.readStart(request));

  @override
  Future<ApiResult<void>> saveMode(SaveModeRequest request) =>
      ErrorHandler.guard(() => _modes.save(request));
}
