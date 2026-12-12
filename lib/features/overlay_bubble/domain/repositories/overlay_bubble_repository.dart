import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/overlay_bubble/data/models/capture_outcome.dart';

abstract class OverlayBubbleRepository {
  /// Short touches on the collapsed bubble.
  Stream<void> get bubbleTaps;

  /// The bubble was dropped on the ✕ target.
  Stream<void> get stopRequests;

  /// Saves every position the bubble settles at after a drag.
  void startSavingPosition();

  /// Moves the bubble to where it was parked last time, if anywhere.
  Future<ApiResult<void>> restorePosition();

  /// Hides the bubble, grabs one frame and classifies it.
  Future<ApiResult<CaptureOutcome>> capture();

  /// Grows the overlay window to the whole screen.
  Future<ApiResult<void>> expand();

  /// Shrinks the overlay window back to the bubble.
  Future<ApiResult<void>> collapse();

  /// Stops the service; the overlay engine goes away with it.
  Future<ApiResult<void>> stop();

  Future<void> dispose();
}
