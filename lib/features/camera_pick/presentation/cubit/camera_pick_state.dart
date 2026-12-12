part of 'camera_pick_cubit.dart';

class CameraPickState {
  const CameraPickState({
    this.status = RequestStatus.initial,
    this.controller,
    this.live,
    this.denied = false,
    this.freezing = false,
    this.screen,
    this.openId = 0,
    this.failedId = 0,
    this.paused = false,
  });

  final RequestStatus status;

  /// Set while the preview runs.
  final CameraController? controller;

  /// The color under the reticle; null until the first preview frame.
  final ArgbColor? live;

  /// The last failure was the permission being refused.
  final bool denied;
  final bool freezing;

  /// The frozen frame to open; [openId] changes once per frame.
  final CapturedScreen? screen;
  final int openId;

  /// Changes each time a freeze fails.
  final int failedId;

  /// The camera was released for the background and is to start again.
  final bool paused;

  String? get liveHex => live == null ? null : ColorFormatter.hex(live!);

  String get errorKey =>
      denied ? LocaleKeys.cameraDenied : LocaleKeys.cameraUnavailable;

  CameraPickState copyWith({
    RequestStatus? status,
    CameraController? controller,
    bool clearController = false,
    ArgbColor? live,
    bool? denied,
    bool? freezing,
    CapturedScreen? screen,
    int? openId,
    int? failedId,
    bool? paused,
  }) {
    return CameraPickState(
      status: status ?? this.status,
      controller: clearController ? null : controller ?? this.controller,
      live: live ?? this.live,
      denied: denied ?? this.denied,
      freezing: freezing ?? this.freezing,
      screen: screen ?? this.screen,
      openId: openId ?? this.openId,
      failedId: failedId ?? this.failedId,
      paused: paused ?? this.paused,
    );
  }
}
