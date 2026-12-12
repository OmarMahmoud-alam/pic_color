part of 'inspector_cubit.dart';

/// How the inspector leaves: the bubble cubit reads it as the pop result.
enum InspectorExit { close, captureAgain }

class InspectorState {
  final RequestStatus decodeStatus;

  /// Read only when `decodeStatus.isSuccess`; disposed when the cubit closes.
  final ui.Image? image;

  /// Set once the inspector should pop: by a button, by rotation (stale
  /// frame) or by a failed decode. The listener section pops it.
  final InspectorExit? exit;

  bool get closeRequested => exit != null;

  final InspectorMode mode;

  const InspectorState({
    this.decodeStatus = RequestStatus.initial,
    this.image,
    this.exit,
    this.mode = InspectorMode.picker,
  });

  InspectorState copyWith({
    RequestStatus? decodeStatus,
    ui.Image? image,
    InspectorExit? exit,
    InspectorMode? mode,
  }) {
    return InspectorState(
      decodeStatus: decodeStatus ?? this.decodeStatus,
      image: image ?? this.image,
      exit: exit ?? this.exit,
      mode: mode ?? this.mode,
    );
  }
}
