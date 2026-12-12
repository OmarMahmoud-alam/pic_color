/// Central registry of asset paths. Widgets must reference assets through
/// this helper — never hardcode a raw asset path inline.
class AppAssets {
  const AppAssets._();

  static const String _images = 'assets/images';

  /// The bubble mark, drawn by `tool/make_icon.py` (splash).
  static const String splashMark = '$_images/splash_mark.png';
}
