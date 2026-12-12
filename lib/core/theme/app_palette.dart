import 'package:flutter/material.dart';

/// Semantic color tokens for one theme. Widgets read these through
/// `context.colors` and never name a raw color — so a new theme is one new
/// `AppPalette` instance in `palettes/`, and nothing else changes.
///
/// Name tokens by **role** (`textHint`, `border`), never by value
/// (`gray400`): a dark or "Islamic green" theme must be able to swap every
/// value without any widget caring.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    // Brand
    required this.primary,
    required this.primaryDark,
    required this.primaryDeep,
    required this.secondary,
    required this.onPrimary,
    // Surfaces
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.divider,
    required this.shadow,
    // Text
    required this.textPrimary,
    required this.textStrong,
    required this.textSecondary,
    required this.textHint,
    required this.textPlaceholder,
    // Status
    required this.error,
    required this.success,
    required this.warning,
    required this.info,
  });

  final Brightness brightness;

  /// Main brand color: buttons, active states, header bars.
  final Color primary;

  /// Pressed / emphasized brand (links on light surfaces).
  final Color primaryDark;

  /// Deepest brand shade — full-bleed brand backgrounds (splash, auth header).
  final Color primaryDeep;

  /// Soft brand tint for chips, selected rows, secondary accents.
  final Color secondary;

  /// Text/icons drawn on top of [primary]/[primaryDeep].
  final Color onPrimary;

  /// Scaffold background.
  final Color background;

  /// Cards, sheets, inputs.
  final Color surface;

  /// Slightly recessed surface: disabled inputs, skeletons, dividers' fill.
  final Color surfaceMuted;

  /// Default input/card outline.
  final Color border;

  /// Hairlines between rows.
  final Color divider;

  /// Base for box shadows (apply opacity at the call site).
  final Color shadow;

  final Color textPrimary;

  /// Headlines that need extra contrast over [textPrimary].
  final Color textStrong;

  /// Supporting copy, subtitles.
  final Color textSecondary;

  /// Hints, captions, disabled text.
  final Color textHint;

  /// Input placeholders and inactive icons — lighter than [textHint].
  final Color textPlaceholder;

  final Color error;
  final Color success;
  final Color warning;
  final Color info;

  bool get isDark => brightness == Brightness.dark;

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? primary,
    Color? primaryDark,
    Color? primaryDeep,
    Color? secondary,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? divider,
    Color? shadow,
    Color? textPrimary,
    Color? textStrong,
    Color? textSecondary,
    Color? textHint,
    Color? textPlaceholder,
    Color? error,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      secondary: secondary ?? this.secondary,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
      textPrimary: textPrimary ?? this.textPrimary,
      textStrong: textStrong ?? this.textStrong,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      textPlaceholder: textPlaceholder ?? this.textPlaceholder,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: c(primary, other.primary),
      primaryDark: c(primaryDark, other.primaryDark),
      primaryDeep: c(primaryDeep, other.primaryDeep),
      secondary: c(secondary, other.secondary),
      onPrimary: c(onPrimary, other.onPrimary),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      border: c(border, other.border),
      divider: c(divider, other.divider),
      shadow: c(shadow, other.shadow),
      textPrimary: c(textPrimary, other.textPrimary),
      textStrong: c(textStrong, other.textStrong),
      textSecondary: c(textSecondary, other.textSecondary),
      textHint: c(textHint, other.textHint),
      textPlaceholder: c(textPlaceholder, other.textPlaceholder),
      error: c(error, other.error),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      info: c(info, other.info),
    );
  }
}
