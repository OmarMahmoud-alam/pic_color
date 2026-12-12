import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/form/app_input_decoration.dart';
import 'app_palette.dart';
import 'app_text_theme.dart';
import 'app_themes.dart';

/// Turns an [AppThemeDefinition] into Flutter's [ThemeData].
///
/// The palette and text scale ride along as [ThemeExtension]s (read via
/// `context.colors` / `context.textStyles`); the Material [ColorScheme] and
/// component themes are derived from the same palette so stock widgets
/// (dialogs, date picker, progress indicators) match without per-widget
/// styling.
abstract final class AppTheme {
  static ThemeData build(AppThemeDefinition definition) =>
      fromPalette(definition.palette);

  static ThemeData fromPalette(AppPalette p) {
    final text = AppTextTheme.from(p);
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      scaffoldBackgroundColor: p.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.primary,
        brightness: p.brightness,
        primary: p.primary,
        onPrimary: p.onPrimary,
        secondary: p.secondary,
        error: p.error,
        surface: p.surface,
        onSurface: p.textPrimary,
        outline: p.border,
      ),
      fontFamily: AppTextTheme.fontFamily,
      appBarTheme: AppBarTheme(
        // Pages sit on the background; the bar is part of the page.
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: p.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: text.pageTitle.copyWith(color: p.textPrimary),
      ),
      inputDecorationTheme: AppInputDecoration.theme(p, text),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.primary : null,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      extensions: [p, text],
    );
  }
}
