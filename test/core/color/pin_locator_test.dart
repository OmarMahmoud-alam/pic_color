import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

/// [width]×[height] frame filled by [paint] (x, y) → argb.
ScreenFrame paintedFrame(int width, int height, int Function(int, int) paint) {
  final rgba = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final color = ArgbColor(paint(x, y));
      final offset = (y * width + x) * 4;
      rgba
        ..[offset] = color.red
        ..[offset + 1] = color.green
        ..[offset + 2] = color.blue
        ..[offset + 3] = 0xFF;
    }
  }
  return ScreenFrame(width: width, height: height, densityDpi: 480, rgba: rgba);
}

void main() {
  test('8 clear colors: 8 pins, each on its own color', () {
    const colors = [
      0xFFE53935,
      0xFF1E88E5,
      0xFF43A047,
      0xFFFDD835,
      0xFF8E24AA,
      0xFFFF6D00,
      0xFF212121,
      0xFFFAFAFA,
    ];
    // A 4×2 grid of 40×40 tiles.
    final frame = paintedFrame(
      160,
      80,
      (x, y) => colors[(y ~/ 40) * 4 + x ~/ 40],
    );
    final pins = PinLocator.locate(
      PinRequest(frame: frame, colors: [for (final c in colors) ArgbColor(c)]),
    );
    expect(pins, hasLength(8));
    for (final pin in pins) {
      final px = (pin.x * frame.width).floor();
      final py = (pin.y * frame.height).floor();
      expect(frame.pixelAt(px, py), pin.color, reason: 'pin of ${pin.color}');
    }
  });

  test(
    'two regions of one color: the pin is inside the larger, not between',
    () {
      // Blue on the left (30 columns) and right (10 columns), white between.
      final frame = paintedFrame(
        100,
        40,
        (x, y) => x < 30 || x >= 90 ? 0xFF1E88E5 : 0xFFFFFFFF,
      );
      final pins = PinLocator.locate(
        PinRequest(frame: frame, colors: const [ArgbColor(0xFF1E88E5)]),
      );
      expect(pins.single.x * 100, inInclusiveRange(10, 20));
      expect(pins.single.y * 40, inInclusiveRange(15, 25));
    },
  );

  test('an L shape: the pin is in its thick part, not the empty corner', () {
    // Thick vertical bar plus a thin arm along the bottom.
    final frame = paintedFrame(
      100,
      100,
      (x, y) => x < 40 || y >= 90 ? 0xFF43A047 : 0xFFFFFFFF,
    );
    final pin = PinLocator.locate(
      PinRequest(frame: frame, colors: const [ArgbColor(0xFF43A047)]),
    ).single;
    expect(
      frame.pixelAt((pin.x * 100).floor(), (pin.y * 100).floor()),
      const ArgbColor(0xFF43A047),
    );
    expect(pin.x * 100, lessThan(40));
  });

  test('a color not on the screen gets no pin', () {
    final frame = paintedFrame(20, 20, (x, y) => 0xFFFFFFFF);
    final pins = PinLocator.locate(
      PinRequest(
        frame: frame,
        colors: const [ArgbColor(0xFFFFFFFF), ArgbColor(0xFFE53935)],
      ),
    );
    expect(pins.map((p) => p.color), const [ArgbColor(0xFFFFFFFF)]);
  });

  group('mask', () {
    test('lights the target and near shades only; threshold widens it', () {
      final frame = paintedFrame(
        3,
        1,
        (x, y) => const [0xFF1DA1F2, 0xFF22A5F2, 0xFFE53935][x],
      );
      final field = ColorMask.distances(
        MaskFieldRequest(frame: frame, target: const ArgbColor(0xFF1DA1F2)),
      );
      expect(field[0], 0);
      final tight = ColorMask.overlay(field, 1);
      expect(
        [tight[3], tight[7], tight[11]],
        [0, ColorMask.dimAlpha, ColorMask.dimAlpha],
      );
      final wide = ColorMask.overlay(field, 6);
      expect([wide[3], wide[7], wide[11]], [0, 0, ColorMask.dimAlpha]);
      expect(ColorMask.litShare(field, 6), closeTo(2 / 3, 1e-9));
    });

    test('a new threshold on a 720px field takes well under 150ms', () {
      final frame = paintedFrame(
        324,
        720,
        (x, y) => 0xFF000000 | (x * 7919 + y * 104729),
      );
      final field = ColorMask.distances(
        MaskFieldRequest(frame: frame, target: const ArgbColor(0xFF808080)),
      );
      final watch = Stopwatch()..start();
      ColorMask.overlay(field, 12);
      watch.stop();
      expect(watch.elapsedMilliseconds, lessThan(150));
    });
  });
}
