import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/app_palette.dart';
import 'package:pic_color/core/theme/app_text_theme.dart';
import 'package:pic_color/core/theme/theme_x.dart';

/// The one visual definition of an input: surface fill, 8px radius, 1.5px
/// border (border → primary on focus → error), 56px tall. Every form widget
/// in this folder builds on it, and [theme] installs the same look as the
/// app's `InputDecorationTheme` so a raw `TextFormField` still matches.
/// Colors come from the active [AppPalette], so inputs follow the theme.
abstract final class AppInputDecoration {
  static const double height = 56;
  static const double radius = 8;
  static const double borderWidth = 1.5;
  static const EdgeInsetsGeometry contentPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 16);

  static OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(radius),
    borderSide: BorderSide(color: color, width: borderWidth),
  );

  /// Installed by `AppTheme` for the given palette.
  static InputDecorationTheme theme(AppPalette p, AppTextTheme text) =>
      InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: contentPadding,
        hintStyle: text.hint,
        labelStyle: text.label,
        errorStyle: text.hint.copyWith(color: p.error),
        errorMaxLines: 2,
        border: border(p.border),
        enabledBorder: border(p.border),
        focusedBorder: border(p.primary),
        errorBorder: border(p.error),
        focusedErrorBorder: border(p.error),
        disabledBorder: border(p.surfaceMuted),
        prefixIconColor: p.textHint,
        suffixIconColor: p.textHint,
      );

  /// Decoration for a field. Pass only what differs per field.
  static InputDecoration build(
    BuildContext context, {
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? errorText,
    bool enabled = true,
    Color? fillColor,
  }) {
    final colors = context.colors;
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      errorText: errorText,
      enabled: enabled,
      fillColor: fillColor ?? (enabled ? colors.surface : colors.surfaceMuted),
    );
  }
}
