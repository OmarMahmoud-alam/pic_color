import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';

/// The mode the inspector opens on (`settings.reopenLastMode`).
class ReadStartModeRequest {
  const ReadStartModeRequest();
}

/// Remembers [mode] as `overlay.lastMode`.
class SaveModeRequest {
  const SaveModeRequest(this.mode);

  final InspectorMode mode;
}
