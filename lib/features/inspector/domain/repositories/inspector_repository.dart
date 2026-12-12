import 'dart:ui' as ui;

import 'package:pic_color/core/color/screen_frame.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';

abstract class InspectorRepository {
  /// The screen rotated: the frozen frame no longer matches it.
  Stream<void> get configurationChanges;

  /// Turns the packed RGBA frame into an image Flutter can paint.
  Future<ApiResult<ui.Image>> decode(ScreenFrame frame);

  /// Closes the gate timing (FR-024).
  Future<ApiResult<void>> reportFrozenShown();

  Future<ApiResult<InspectorMode>> startMode(ReadStartModeRequest request);

  Future<ApiResult<void>> saveMode(SaveModeRequest request);
}
