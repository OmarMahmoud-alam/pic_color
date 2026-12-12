import 'package:flutter/material.dart';
import 'package:pic_color/core/theme/palettes/dark_palette.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('registry ships light and dark, dark (graphite) by default', () {
    expect(AppThemes.all.map((t) => t.id), ['light', 'dark']);
    expect(AppThemes.defaultId, 'dark');
    expect(AppThemes.supportsSystem, isTrue);
  });

  test('ThemeData exposes palette and text theme extensions', () {
    final theme = AppTheme.build(AppThemes.defaultTheme);
    expect(theme.extension<AppPalette>(), same(AppThemes.defaultTheme.palette));
    expect(theme.extension<AppTextTheme>(), isNotNull);
    expect(theme.brightness, Brightness.dark);
  });

  test('dark palette builds a dark ThemeData with matching roles', () {
    final theme = AppTheme.fromPalette(darkPalette);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, darkPalette.background);
    expect(
      theme.extension<AppTextTheme>()!.body.color,
      darkPalette.textPrimary,
    );
  });

  testWidgets('context.colors falls back to the default palette', (t) async {
    late AppPalette seen;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            seen = context.colors;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, same(AppThemes.defaultTheme.palette));
  });
}
