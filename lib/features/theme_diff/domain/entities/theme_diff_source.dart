import 'package:pic_color/core/library/library.dart';

/// [palette] and the other palettes from its app, newest first.
class ThemeDiffSource {
  const ThemeDiffSource({required this.palette, required this.others});

  final SavedPalette palette;
  final List<SavedPalette> others;
}
