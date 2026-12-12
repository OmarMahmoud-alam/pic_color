import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';

abstract class ColorFormatLocalDataSource {
  /// The saved format, or [ColorFormat.hex] when none is saved.
  ColorFormat read(ReadColorFormatRequest request);

  Future<void> write(SaveColorFormatRequest request);
}
