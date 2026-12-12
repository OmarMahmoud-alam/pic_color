import 'app_palette.dart';
import 'palettes/dark_palette.dart';
import 'palettes/light_palette.dart';

/// One selectable theme: a stable [id] (persisted), its [palette], and the
/// translation key of its display name (for a theme picker).
class AppThemeDefinition {
  const AppThemeDefinition({
    required this.id,
    required this.palette,
    required this.nameKey,
  });

  final String id;
  final AppPalette palette;

  /// Dotted translation key, e.g. `settings.themeLight`.
  final String nameKey;
}

/// Registry of the themes this app offers. Dark (graphite) is the default:
/// a neutral UI keeps inspected colors readable (design/pic_color.figcraft).
///
/// Adding a theme = a palette file in `palettes/` + one entry here (+ its
/// name in both `.arb` files). Examples: `dark` (see `dark_palette.dart`),
/// `islamic` (green brand, cream surfaces), `classic` … — each is just
/// another [AppPalette]. Nothing in `features/` changes.
///
/// When both a light and a dark theme are registered, the controller also
/// offers [AppThemeController.systemId] ("follow the device").
abstract final class AppThemes {
  static const String defaultId = 'dark';

  static const List<AppThemeDefinition> all = [
    AppThemeDefinition(
      id: 'light',
      palette: lightPalette,
      nameKey: 'settings.themeLight',
    ),
    AppThemeDefinition(
      id: 'dark',
      palette: darkPalette,
      nameKey: 'settings.themeDark',
    ),
  ];

  static AppThemeDefinition get defaultTheme => byId(defaultId)!;

  static AppThemeDefinition? byId(String id) {
    for (final theme in all) {
      if (theme.id == id) return theme;
    }
    return null;
  }

  static bool get supportsMultipleThemes => all.length > 1;

  static AppThemeDefinition? get lightTheme =>
      all.where((t) => !t.palette.isDark).firstOrNull;
  static AppThemeDefinition? get darkTheme =>
      all.where((t) => t.palette.isDark).firstOrNull;

  /// True when a "system" option makes sense (one light + one dark theme).
  static bool get supportsSystem => lightTheme != null && darkTheme != null;
}
