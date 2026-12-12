enum OverlayStatus {
  stopped,
  starting,
  running;

  static OverlayStatus fromName(Object? name) => OverlayStatus.values
      .firstWhere((status) => status.name == name, orElse: () => stopped);
}
