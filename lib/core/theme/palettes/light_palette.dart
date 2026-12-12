import 'package:flutter/material.dart';

import '../app_palette.dart';

/// Default theme. Raw values come from the design system ramp — they are
/// named here once and referenced by role everywhere else.
///
/// To re-skin an app: change the values in this file (or copy it as a new
/// palette and register it in `app_themes.dart`).
const AppPalette lightPalette = AppPalette(
  brightness: Brightness.light,
  // Brand (Royal Blue ramp)
  primary: Color(0xFF6B69F2), // royalBlue500
  primaryDark: Color(0xFF4420C5), // royalBlue800
  primaryDeep: Color(0xFF210C6A), // royalBlue950
  secondary: Color(0xFFB8C0F9), // royalBlue300
  onPrimary: Color(0xFFFFFFFF),
  // Surfaces (Gray ramp)
  background: Color(0xFFFAFAFA), // gray50
  surface: Color(0xFFFFFFFF),
  surfaceMuted: Color(0xFFF4F4F4), // gray100
  border: Color(0xFFE6E6E6), // gray200
  divider: Color(0xFFD4D4D4), // gray300
  shadow: Color(0xFF000000),
  // Text
  textPrimary: Color(0xFF1A1A1A), // gray900
  textStrong: Color(0xFF0A0A0A), // gray950
  textSecondary: Color(0xFF545454), // gray600
  textHint: Color(0xFF737373), // gray500
  textPlaceholder: Color(0xFF959595), // gray400
  // Status
  error: Color(0xFFFF3333),
  success: Color(0xFF28A745),
  warning: Color(0xFFF59E0B),
  info: Color(0xFF0EA5E9),
);
