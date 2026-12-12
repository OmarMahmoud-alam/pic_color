import 'package:flutter/material.dart';

import '../app_palette.dart';

/// Graphite palette from the "Palette" collection in
/// `design/pic_color.figcraft`: no brand hue, so inspected colors read true.
const AppPalette darkPalette = AppPalette(
  brightness: Brightness.dark,
  primary: Color(0xFFF4F4F6),
  primaryDark: Color(0xFFD6D6DB),
  primaryDeep: Color(0xFF0E0F12),
  secondary: Color(0xFF202127),
  onPrimary: Color(0xFF0E0F12),
  background: Color(0xFF0E0F12),
  surface: Color(0xFF17181C),
  surfaceMuted: Color(0xFF202127),
  border: Color(0xFF2C2D34),
  divider: Color(0xFF23242A),
  shadow: Color(0xFF000000),
  textPrimary: Color(0xFFF4F4F6),
  textStrong: Color(0xFFFFFFFF),
  textSecondary: Color(0xFFA3A4AD),
  textHint: Color(0xFF6E6F78),
  textPlaceholder: Color(0xFF6E6F78),
  error: Color(0xFFFF6B6B),
  success: Color(0xFF4ADE9B),
  warning: Color(0xFFFFC857),
  info: Color(0xFF7AB8FF),
);
