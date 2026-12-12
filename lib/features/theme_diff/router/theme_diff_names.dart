/// `/palettes/:id/compare` (F34).
class ThemeDiffRouterNames {
  const ThemeDiffRouterNames._();

  static const String path = '/palettes/:id/compare';

  static String compare(int paletteId) => '/palettes/$paletteId/compare';
}
