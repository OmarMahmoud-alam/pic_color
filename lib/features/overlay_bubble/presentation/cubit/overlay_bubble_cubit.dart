import 'dart:async';

import 'package:logging/logging.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/overlay_bubble/data/models/capture_outcome.dart';
import 'package:pic_color/features/overlay_bubble/domain/repositories/overlay_bubble_repository.dart';
import 'package:pic_color/translate/translate.dart';

part 'overlay_bubble_state.dart';

/// Turns a bubble tap into a frozen frame, a "blocked" notice or an error.
class OverlayBubbleCubit extends SafeCubit<OverlayBubbleState> {
  OverlayBubbleCubit(this._repository) : super(const OverlayBubbleState()) {
    _taps = _repository.bubbleTaps.listen((_) => unawaited(capture()));
    _stops = _repository.stopRequests.listen((_) => unawaited(stop()));
    _repository.startSavingPosition();
  }

  static final Logger _logger = Logger('OverlayBubbleCubit');

  final OverlayBubbleRepository _repository;
  late final StreamSubscription<void> _taps;
  late final StreamSubscription<void> _stops;

  /// Puts the bubble back where it was parked last time (US3).
  Future<void> restorePosition() async =>
      _logIfFailed('restorePosition', await _repository.restorePosition());

  /// Dropped on ✕ (or "Stop" from the overlay): clear whatever is shown,
  /// then stop the service. The engine is destroyed right after.
  Future<void> stop() async {
    emit(const OverlayBubbleState());
    _logIfFailed('stop', await _repository.stop());
  }

  Future<void> capture() async {
    // A second tap while a capture runs (or while a result is shown) is noise.
    if (!state.captureStatus.isInitial) return;
    emit(const OverlayBubbleState(captureStatus: RequestStatus.loading));

    final result = await _repository.capture();
    await result.fold(
      onSuccess: (outcome) async {
        _logIfFailed('expand', await _repository.expand());
        emit(
          OverlayBubbleState(
            captureStatus: RequestStatus.success,
            outcome: outcome,
          ),
        );
      },
      onFailure: (failure) async {
        _logIfFailed('expand', await _repository.expand());
        emit(
          OverlayBubbleState(
            captureStatus: RequestStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  /// Back to the bubble: after the inspector closes or a notice is dismissed.
  Future<void> dismiss() async {
    _logIfFailed('collapse', await _repository.collapse());
    emit(const OverlayBubbleState());
  }

  /// "Capture again" / "Try again": the window may stay expanded, since the
  /// native side hides it before grabbing the frame.
  Future<void> captureAgain() async {
    emit(const OverlayBubbleState());
    await capture();
  }

  /// Window and service calls the user cannot act on: logged, not shown.
  void _logIfFailed(String action, ApiResult<void> result) => result.fold(
    onSuccess: (_) {},
    onFailure: (failure) =>
        _logger.warning('$action failed: ${failure.message}'),
  );

  @override
  Future<void> close() async {
    await _taps.cancel();
    await _stops.cancel();
    await _repository.dispose();
    return super.close();
  }
}
