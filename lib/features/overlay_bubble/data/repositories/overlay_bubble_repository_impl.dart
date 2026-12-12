import 'dart:async';

import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'package:pic_color/core/platform/screen_capture_service.dart';
import 'package:pic_color/features/overlay_bubble/data/data_sources/bubble_position_local_data_source.dart';
import 'package:pic_color/features/overlay_bubble/data/models/capture_outcome.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/overlay_bubble_repository.dart';

class OverlayBubbleRepositoryImpl implements OverlayBubbleRepository {
  OverlayBubbleRepositoryImpl(
    this._capture,
    this._window,
    this._bridge,
    this._position,
  );

  final ScreenCaptureService _capture;
  final OverlayWindow _window;
  final OverlayBridge _bridge;
  final BubblePositionLocalDataSource _position;
  StreamSubscription<BubblePosition>? _moves;

  @override
  Stream<void> get bubbleTaps => _window.bubbleTaps;

  @override
  Stream<void> get stopRequests => _window.stopRequests;

  @override
  void startSavingPosition() {
    _moves ??= _window.bubbleMoves.listen(_position.write);
  }

  @override
  Future<ApiResult<void>> restorePosition() => ErrorHandler.guard(() async {
    final saved = _position.read();
    if (saved != null) await _window.moveBubble(saved);
  });

  @override
  Future<ApiResult<CaptureOutcome>> capture() => ErrorHandler.guard(() async {
    final screen = await _capture.capture();
    return CaptureOutcome(
      kind: screen.frame.isBlank ? CaptureKind.blocked : CaptureKind.frozen,
      screen: screen,
    );
  });

  @override
  Future<ApiResult<void>> expand() => ErrorHandler.guard(_window.expand);

  @override
  Future<ApiResult<void>> collapse() => ErrorHandler.guard(_window.collapse);

  @override
  Future<ApiResult<void>> stop() => ErrorHandler.guard(_bridge.stop);

  @override
  Future<void> dispose() async {
    await _moves?.cancel();
    _moves = null;
  }
}
