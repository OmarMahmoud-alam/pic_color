import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_themes.dart';

/// Holds the selected theme and persists it. Registered as a singleton;
/// `App` rebuilds `MaterialApp` from it, `context.setTheme(id)` changes it.
///
/// With a single registered theme (the default) this is inert — it always
/// resolves to [AppThemes.defaultTheme] and a theme picker has nothing to
/// show. Register more themes in [AppThemes.all] to activate it.
class AppThemeController extends ChangeNotifier {
  AppThemeController._(this._themeId);

  static const String _key = 'theme_id';

  /// Special id: pick light/dark from the device setting. Only valid when
  /// [AppThemes.supportsSystem].
  static const String systemId = 'system';

  String _themeId;

  String get themeId => _themeId;

  bool get followsSystem => _themeId == systemId;

  /// Ids a settings picker should offer.
  List<String> get availableIds => [
    if (AppThemes.supportsSystem) systemId,
    for (final theme in AppThemes.all) theme.id,
  ];

  static Future<AppThemeController> restore() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    return AppThemeController._(_valid(saved) ? saved! : AppThemes.defaultId);
  }

  static bool _valid(String? id) {
    if (id == null) return false;
    if (id == systemId) return AppThemes.supportsSystem;
    return AppThemes.byId(id) != null;
  }

  /// The theme to use for a given platform brightness (matters only for
  /// [systemId]).
  AppThemeDefinition resolve(Brightness platformBrightness) {
    if (followsSystem) {
      final preferDark = platformBrightness == Brightness.dark;
      return (preferDark ? AppThemes.darkTheme : AppThemes.lightTheme) ??
          AppThemes.defaultTheme;
    }
    return AppThemes.byId(_themeId) ?? AppThemes.defaultTheme;
  }

  Future<void> setTheme(String id) async {
    if (!_valid(id) || id == _themeId) return;
    _themeId = id;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, id);
  }
}
