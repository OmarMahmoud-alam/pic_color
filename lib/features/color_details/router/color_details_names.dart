import 'package:pic_color/core/color/color.dart';

class ColorDetailsRouterNames {
  const ColorDetailsRouterNames._();

  static const String path = '/color/:argb';

  static String location(ArgbColor color) =>
      '/color/${color.value.toRadixString(16)}';

  /// Null for a bad link; the route then shows nothing to inspect.
  static ArgbColor? parse(String? argb) {
    final value = int.tryParse(argb ?? '', radix: 16);
    return value == null ? null : ArgbColor(value);
  }
}
