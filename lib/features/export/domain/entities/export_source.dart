import 'package:pic_color/core/color/color.dart';

/// What the export screen works on: a palette's colors, or a seed scheme
/// (whose Flutter file spells out every role, F20).
class ExportSource {
  const ExportSource({required this.palette, this.seed});

  final ExportPalette palette;
  final SeedScheme? seed;
}
