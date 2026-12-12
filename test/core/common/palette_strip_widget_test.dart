import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/core/theme/theme.dart';

void main() {
  testWidgets('every swatch fills the strip height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemes.defaultTheme),
        home: const Scaffold(
          body: Column(
            children: [
              PaletteStripWidget(
                swatches: [
                  PaletteSwatch(color: ArgbColor(0xFFFF0000), share: 0.9),
                  PaletteSwatch(color: ArgbColor(0xFF0000FF), share: 0.1),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final bars = find.descendant(
      of: find.byType(PaletteStripWidget),
      matching: find.byType(ColoredBox),
    );
    expect(bars, findsNWidgets(2));
    expect(tester.getSize(bars.first).height, greaterThan(40));
    expect(tester.getSize(bars.last).height, greaterThan(40));
    expect(
      tester.getSize(bars.first).width,
      greaterThan(tester.getSize(bars.last).width),
    );
  });
}
