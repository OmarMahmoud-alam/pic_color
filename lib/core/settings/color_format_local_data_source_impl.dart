import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/color/color.dart';
import 'color_format_local_data_source.dart';

/// Key from docs/DATA.md §3: `settings.colorFormat`, a [ColorFormat.name].
class ColorFormatLocalDataSourceImpl implements ColorFormatLocalDataSource {
  ColorFormatLocalDataSourceImpl(this._storage);

  static const String key = 'settings.colorFormat';
  final LocalStorage _storage;

  @override
  ColorFormat read(ReadColorFormatRequest request) {
    final saved = _storage.readString(key);
    return ColorFormat.values.firstWhere(
      (format) => format.name == saved,
      orElse: () => ColorFormat.hex,
    );
  }

  @override
  Future<void> write(SaveColorFormatRequest request) =>
      _storage.writeString(key, request.format.name);
}
