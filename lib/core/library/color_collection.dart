import 'package:pic_color/core/color/color.dart';

/// A named group of saved colors (F17). One color can sit in many.
class ColorCollection {
  const ColorCollection({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.colorCount,
    this.preview = const [],
  });

  final int id;
  final String name;
  final int sortOrder;
  final int colorCount;

  /// The newest few colors, for the list's strip.
  final List<ArgbColor> preview;
}
