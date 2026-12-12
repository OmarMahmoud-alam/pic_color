import 'dart:convert';
import 'dart:typed_data';

import '../color_format.dart';
import 'export_format.dart';
import 'export_palette.dart';

/// Adobe Swatch Exchange (`.ase`, F33): a group named after the palette
/// holding one RGB swatch per color. Big-endian throughout.
abstract final class AseEncoder {
  static const int _groupStart = 0xC001;
  static const int _groupEnd = 0xC002;
  static const int _color = 0x0001;
  static const int _global = 0;

  static Uint8List encode(ExportPalette palette) {
    final named = PaletteExporter.named(palette);
    final out = BytesBuilder()
      ..add(ascii.encode('ASEF'))
      ..add(_u16(1))
      ..add(_u16(0))
      ..add(_u32(named.length + 2));

    out
      ..add(_u16(_groupStart))
      ..add(_block(_name(palette.name)));
    for (final (role, entry) in named) {
      final color = entry.color;
      final body = BytesBuilder()
        ..add(_name('${ColorFormatter.hex(color)} $role'))
        ..add(ascii.encode('RGB '))
        ..add(_f32(color.red / 255))
        ..add(_f32(color.green / 255))
        ..add(_f32(color.blue / 255))
        ..add(_u16(_global));
      out
        ..add(_u16(_color))
        ..add(_block(body.takeBytes()));
    }
    out
      ..add(_u16(_groupEnd))
      ..add(_u32(0));
    return out.takeBytes();
  }

  /// Length in UTF-16 units including the trailing 0, then UTF-16BE.
  static Uint8List _name(String text) {
    final units = [...text.codeUnits, 0];
    final out = BytesBuilder()..add(_u16(units.length));
    for (final unit in units) {
      out.add(_u16(unit));
    }
    return out.takeBytes();
  }

  static Uint8List _block(List<int> body) =>
      (BytesBuilder()
            ..add(_u32(body.length))
            ..add(body))
          .takeBytes();

  static Uint8List _u16(int v) =>
      (ByteData(2)..setUint16(0, v)).buffer.asUint8List();

  static Uint8List _u32(int v) =>
      (ByteData(4)..setUint32(0, v)).buffer.asUint8List();

  static Uint8List _f32(double v) =>
      (ByteData(4)..setFloat32(0, v)).buffer.asUint8List();
}
