import 'dart:typed_data';

/// ΔE from the highlighted color, one value per cell of a shrunk frame.
class MaskField {
  const MaskField({
    required this.distances,
    required this.width,
    required this.height,
  });

  final Float32List distances;
  final int width;
  final int height;
}
