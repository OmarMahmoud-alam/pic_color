/// Central registry of asset paths. Widgets must reference assets through
/// this helper — never hardcode a raw asset path inline.
///
/// Group constants by feature and prefix icons with `ic`. When a Figma MCP
/// server is connected, export the real asset from the design (see the
/// Figma section in CLAUDE.md) rather than substituting a Material icon.
class AppAssets {
  const AppAssets._();

  static const String _icons = 'assets/icons';
  static const String _images = 'assets/images';
  static const String _onboardingImages = '$_images/onboarding';

  // Brand
  static const String logo = '$_icons/logo.svg';
  static const String logoWhite = '$_icons/logo_white.svg';
  static const String logo2 = '$_icons/logo2.svg';
  static const String appIcon = '$_images/mainicon.png';

  /// The bubble mark, drawn by `tool/make_icon.py` (splash).
  static const String splashMark = '$_images/splash_mark.png';

  // Onboarding
  static const String onboardingIllustration1 =
      '$_onboardingImages/onboarding_1.png';
  static const String onboardingIllustration2 =
      '$_onboardingImages/onboarding_2.png';
  static const String onboardingIllustration3 =
      '$_onboardingImages/onboarding_3.png';

  // Auth header (shared purple-header motif: backdrop + glow + logo mark)
  static const String authHeaderBackdrop = '$_icons/header_backdrop_star.png';
  static const String authHeaderGlow = '$_icons/header_backdrop_light.png';
  static const String authHeaderLogoMark = '$_icons/logo_mark.svg';

  // Login
  static const String flagSaudi = '$_icons/flag_saudi.png';
  static const String icArrowDown = '$_icons/ic_arrow_down.svg';
  static const String icInfoCircle = '$_icons/ic_info_circle.svg';

  // Shared directional icons. Exported in their base (LTR) orientation; the
  // widgets mirror them under RTL at render time.
  static const String icArrowBack = '$_icons/ic_arrow_back.svg';
  static const String icChevron = '$_icons/ic_chevron.svg';
  static const String icSettingsChevron = '$_icons/ic_settings_chevron.svg';
}
