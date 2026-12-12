/// Screen capture is not a step: it is asked on the first bubble tap and the
/// screen only explains it (FR-018).
enum PermissionKind { overlay, notifications, usageAccess }

class PermissionStep {
  const PermissionStep({
    required this.kind,
    required this.isRequired,
    required this.isGranted,
  });

  final PermissionKind kind;
  final bool isRequired;
  final bool isGranted;

  @override
  bool operator ==(Object other) =>
      other is PermissionStep &&
      other.kind == kind &&
      other.isRequired == isRequired &&
      other.isGranted == isGranted;

  @override
  int get hashCode => Object.hash(kind, isRequired, isGranted);
}
