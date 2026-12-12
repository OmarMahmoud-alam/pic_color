import 'package:pic_color/core/color/color.dart';

/// Reads the format the picker shows first (`settings.colorFormat`).
class ReadColorFormatRequest {
  const ReadColorFormatRequest();
}

/// Remembers [format] as the picker's default.
class SaveColorFormatRequest {
  const SaveColorFormatRequest(this.format);

  final ColorFormat format;
}
