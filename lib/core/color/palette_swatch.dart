import 'argb_color.dart';

class PaletteSwatch {
  const PaletteSwatch({required this.color, required this.share});

  final ArgbColor color;

  /// Fraction of the sampled pixels, 0–1.
  final double share;

  @override
  bool operator ==(Object other) =>
      other is PaletteSwatch && other.color == color && other.share == share;

  @override
  int get hashCode => Object.hash(color, share);

  @override
  String toString() => 'PaletteSwatch($color, $share)';
}
