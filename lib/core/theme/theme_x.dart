import 'package:flutter/material.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'app_palette.dart';
import 'app_text_theme.dart';
import 'app_theme_controller.dart';
import 'app_themes.dart';

/// `context.colors.primary`, `context.textStyles.body` — the only way
/// widgets reach colors and typography.
extension ThemeX on BuildContext {
  /// Falls back to the default theme when the tree has no `AppTheme` (widget
  /// tests, previews) instead of throwing.
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppThemes.defaultTheme.palette;

  AppTextTheme get textStyles =>
      Theme.of(this).extension<AppTextTheme>() ??
      AppTextTheme.from(AppThemes.defaultTheme.palette);

  bool get isDarkTheme => colors.isDark;

  /// Switches the app theme (`'light'`, `'dark'`, `AppThemeController.systemId`
  /// …) and persists it. No-op for ids not in `AppThemes.all`.
  Future<void> setTheme(String id) => sl<AppThemeController>().setTheme(id);
}
