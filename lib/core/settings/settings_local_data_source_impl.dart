import 'dart:async';

import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/color/color.dart';
import 'app_settings.dart';
import 'color_format_local_data_source_impl.dart';
import 'settings_local_data_source.dart';
import 'settings_requests.dart';

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  SettingsLocalDataSourceImpl(this._storage);

  static const String bubbleSizeKey = 'settings.bubbleSize';
  static const String hapticsKey = 'settings.haptics';
  static const String paletteSizeKey = 'settings.paletteSize';
  static const String reopenLastModeKey = 'settings.reopenLastMode';
  static const String shakeKey = 'settings.shakeToCapture';
  static const String speakKey = 'settings.speakColor';

  final LocalStorage _storage;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  AppSettings read(ReadSettingsRequest request) {
    const defaults = AppSettings();
    final format = _storage.readString(ColorFormatLocalDataSourceImpl.key);
    final size = _storage.readString(bubbleSizeKey);
    return defaults.copyWith(
      format: ColorFormat.values.where((f) => f.name == format).firstOrNull,
      bubbleSize: BubbleSize.values.where((s) => s.name == size).firstOrNull,
      haptics: _storage.readBool(hapticsKey),
      paletteSize: _storage.readInt(paletteSizeKey),
      reopenLastMode: _storage.readBool(reopenLastModeKey),
      shakeToCapture: _storage.readBool(shakeKey),
      speakColor: _storage.readBool(speakKey),
    );
  }

  @override
  Future<void> write(SaveSettingsRequest request) async {
    final settings = request.settings;
    await _storage.writeString(
      ColorFormatLocalDataSourceImpl.key,
      settings.format.name,
    );
    await _storage.writeString(bubbleSizeKey, settings.bubbleSize.name);
    await _storage.writeBool(hapticsKey, value: settings.haptics);
    await _storage.writeInt(paletteSizeKey, settings.paletteSize);
    await _storage.writeBool(reopenLastModeKey, value: settings.reopenLastMode);
    await _storage.writeBool(shakeKey, value: settings.shakeToCapture);
    await _storage.writeBool(speakKey, value: settings.speakColor);
    _changes.add(null);
  }

  @override
  Future<void> reload(ReloadSettingsRequest request) => _storage.reload();
}
