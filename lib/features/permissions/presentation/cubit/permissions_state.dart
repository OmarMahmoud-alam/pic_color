part of 'permissions_cubit.dart';

class PermissionsState {
  /// The first read of the steps; refreshes on resume do not touch it.
  final RequestStatus loadStatus;
  final List<PermissionStep> steps;

  /// Starting the bubble from the Start button.
  final RequestStatus startStatus;

  /// Translation key; read only when a status `isFailure`.
  final String? errorMessage;

  /// A return visit after the bubble was started once: only the steps that
  /// were missing when the screen opened are shown (FR-021). They stay on
  /// screen once granted, so the card flips to a check instead of vanishing.
  final bool onlyMissing;
  final Set<PermissionKind> missingOnOpen;

  const PermissionsState({
    this.loadStatus = RequestStatus.initial,
    this.steps = const [],
    this.startStatus = RequestStatus.initial,
    this.errorMessage,
    this.onlyMissing = false,
    this.missingOnOpen = const {},
  });

  /// Every required step is granted (FR-020).
  bool get canStart =>
      steps.isNotEmpty &&
      steps.where((step) => step.isRequired).every((step) => step.isGranted);

  /// Translation key under the Start button: why it failed, or why it is
  /// still off. Null once everything is ready.
  String? get startHintKey {
    if (startStatus.isFailure) return errorMessage ?? LocaleKeys.errorsUnknown;
    return canStart ? null : LocaleKeys.permissionsStartHint;
  }

  /// Steps to show: on a return visit only the missing ones (FR-021).
  List<PermissionStep> get visibleSteps => onlyMissing
      ? steps.where((step) => missingOnOpen.contains(step.kind)).toList()
      : steps;

  PermissionsState copyWith({
    RequestStatus? loadStatus,
    List<PermissionStep>? steps,
    RequestStatus? startStatus,
    String? errorMessage,
    bool? onlyMissing,
    Set<PermissionKind>? missingOnOpen,
  }) {
    return PermissionsState(
      loadStatus: loadStatus ?? this.loadStatus,
      steps: steps ?? this.steps,
      startStatus: startStatus ?? this.startStatus,
      errorMessage: errorMessage ?? this.errorMessage,
      onlyMissing: onlyMissing ?? this.onlyMissing,
      missingOnOpen: missingOnOpen ?? this.missingOnOpen,
    );
  }
}
