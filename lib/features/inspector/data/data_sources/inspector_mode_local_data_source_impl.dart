import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/settings/settings_local_data_source_impl.dart';
import 'package:pic_color/features/inspector/data/data_sources/inspector_mode_local_data_source.dart';
import 'package:pic_color/features/inspector/data/models/requests/inspector_requests.dart';
import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';

class InspectorModeLocalDataSourceImpl implements InspectorModeLocalDataSource {
  InspectorModeLocalDataSourceImpl(this._storage);

  static const String lastModeKey = 'overlay.lastMode';
  final LocalStorage _storage;

  @override
  InspectorMode readStart(ReadStartModeRequest request) {
    final reopen =
        _storage.readBool(SettingsLocalDataSourceImpl.reopenLastModeKey) ??
        true;
    if (!reopen) return InspectorMode.picker;
    final saved = _storage.readString(lastModeKey);
    final mode = InspectorMode.values.where((m) => m.name == saved).firstOrNull;
    // An old or unknown name (e.g. the dropped `inspect`) opens the picker.
    return mode ?? InspectorMode.picker;
  }

  @override
  Future<void> save(SaveModeRequest request) =>
      _storage.writeString(lastModeKey, request.mode.name);
}
