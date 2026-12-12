part of 'home_cubit.dart';

class HomeState {
  final OverlayStatus bubble;

  /// The start/stop request in flight.
  final RequestStatus toggleStatus;

  /// Translation key; read only when `toggleStatus.isFailure`.
  final String? errorMessage;

  /// A required permission was revoked; the view routes to the permissions
  /// screen (FR-021).
  final bool permissionsMissing;

  const HomeState({
    this.bubble = OverlayStatus.stopped,
    this.toggleStatus = RequestStatus.initial,
    this.errorMessage,
    this.permissionsMissing = false,
  });

  bool get isOn => bubble != OverlayStatus.stopped;

  /// Translation key for the card title.
  String get titleKey => switch (bubble) {
    OverlayStatus.running => LocaleKeys.homeBubbleRunning,
    OverlayStatus.starting => LocaleKeys.homeBubbleStarting,
    OverlayStatus.stopped => LocaleKeys.homeBubbleStopped,
  };

  /// The "ready" chip, only while the bubble is up.
  String? get chipKey =>
      bubble == OverlayStatus.running ? LocaleKeys.homeBubbleReady : null;

  /// Translation key of the last failed start/stop, if any.
  String? get warningKey => toggleStatus.isFailure
      ? (errorMessage ?? LocaleKeys.errorsUnknown)
      : null;

  HomeState copyWith({
    OverlayStatus? bubble,
    RequestStatus? toggleStatus,
    String? errorMessage,
    bool? permissionsMissing,
  }) {
    return HomeState(
      bubble: bubble ?? this.bubble,
      toggleStatus: toggleStatus ?? this.toggleStatus,
      errorMessage: errorMessage ?? this.errorMessage,
      permissionsMissing: permissionsMissing ?? this.permissionsMissing,
    );
  }
}
