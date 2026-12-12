part of 'overlay_bubble_cubit.dart';

/// Which card replaces the bubble after a tap that did not freeze a frame.
enum CaptureNotice { blocked, consent, failed }

class OverlayBubbleState {
  /// The capture started by the last tap.
  final RequestStatus captureStatus;

  /// Read only when `captureStatus.isSuccess`.
  final CaptureOutcome? outcome;

  /// Translation key; read only when `captureStatus.isFailure`.
  final String? errorMessage;

  const OverlayBubbleState({
    this.captureStatus = RequestStatus.initial,
    this.outcome,
    this.errorMessage,
  });

  /// The bubble is drawn only while nothing else owns the window.
  bool get showsBubble => captureStatus.isInitial;

  /// The card shown instead of the frozen view, or null when there is none:
  /// blank frame (FR-015), declined consent, or another failure.
  CaptureNotice? get notice {
    if (captureStatus.isSuccess && outcome?.isFrozen == false) {
      return CaptureNotice.blocked;
    }
    if (!captureStatus.isFailure) return null;
    return errorMessage == LocaleKeys.errorsPermissionDenied
        ? CaptureNotice.consent
        : CaptureNotice.failed;
  }

  bool get showsNotice => notice != null;

  bool get consentDeclined => notice == CaptureNotice.consent;

  OverlayBubbleState copyWith({
    RequestStatus? captureStatus,
    CaptureOutcome? outcome,
    String? errorMessage,
  }) {
    return OverlayBubbleState(
      captureStatus: captureStatus ?? this.captureStatus,
      outcome: outcome ?? this.outcome,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
