/// A 32-bit ARGB color as an `int`, the one shape colors are stored and sent
/// in. Pure Dart, so it works in isolates and in the domain layer.
class ArgbColor {
  const ArgbColor(int value) : value = value & 0xFFFFFFFF;

  factory ArgbColor.fromRgb({
    required int red,
    required int green,
    required int blue,
    int alpha = 0xFF,
  }) {
    return ArgbColor(
      (_channel(alpha) << 24) |
          (_channel(red) << 16) |
          (_channel(green) << 8) |
          _channel(blue),
    );
  }

  final int value;

  int get alpha => (value >> 24) & 0xFF;
  int get red => (value >> 16) & 0xFF;
  int get green => (value >> 8) & 0xFF;
  int get blue => value & 0xFF;

  bool get isOpaque => alpha == 0xFF;
  ArgbColor get opaque => ArgbColor(value | 0xFF000000);

  /// `0xRRGGBB` without alpha.
  int get rgb => value & 0xFFFFFF;

  static int _channel(int value) => value.clamp(0, 0xFF);

  @override
  bool operator ==(Object other) => other is ArgbColor && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() =>
      'ArgbColor(0x${value.toRadixString(16).padLeft(8, '0').toUpperCase()})';
}
