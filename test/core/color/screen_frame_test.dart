import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

import 'frame_fixtures.dart';

void main() {
  final frame = bandsFrame([(0xFF1DA1F2, 3), (0xFF14171A, 2)]);

  test('pixelAt reads RGBA at the right offset', () {
    expect(frame.pixelAt(0, 0), const ArgbColor(0xFF1DA1F2));
    expect(frame.pixelAt(2, 9), const ArgbColor(0xFF1DA1F2));
    expect(frame.pixelAt(3, 0), const ArgbColor(0xFF14171A));
    expect(() => frame.pixelAt(5, 0), throwsRangeError);
  });

  test('neighborhood is row by row, centred, null outside the frame', () {
    const blue = ArgbColor(0xFF1DA1F2);
    const dark = ArgbColor(0xFF14171A);
    expect(frame.neighborhood(2, 5, 3), [
      blue, blue, dark, //
      blue, blue, dark, //
      blue, blue, dark, //
    ]);
    final corner = frame.neighborhood(0, 0, 3);
    expect(corner.sublist(0, 3), [null, null, null]);
    expect(corner[3], isNull);
    expect(corner[4], blue);
    expect(frame.neighborhood(4, 4, 11), hasLength(121));
  });

  test('cropAround stays inside the frame', () {
    final crop = frame.cropAround(4, 9, 3);
    expect((crop.width, crop.height), (3, 3));
    expect(crop.pixelAt(0, 0), const ArgbColor(0xFF1DA1F2));
    expect(crop.pixelAt(2, 2), const ArgbColor(0xFF14171A));
    final whole = frame.cropAround(0, 0, 256);
    expect((whole.width, whole.height), (5, 10));
  });

  test('toDp divides by density / 160', () {
    expect(frame.toDp(48), 16);
  });

  test('isBlank only when ≥99% of pixels are pure black', () {
    expect(bandsFrame([(0xFF000000, 100)], height: 1).isBlank, isTrue);
    expect(
      bandsFrame([(0xFF000000, 98), (0xFFFFFFFF, 2)], height: 1).isBlank,
      isFalse,
    );
    expect(frame.isBlank, isFalse);
  });

  test('downscaled keeps aspect, real colors and scales density', () {
    final big = bandsFrame([(0xFFFF0000, 300), (0xFF0000FF, 300)], height: 400);
    final small = big.downscaled(60);
    expect(small.width, 60);
    expect(small.height, 40);
    expect(small.densityDpi, 48);
    expect(small.pixelAt(0, 0), const ArgbColor(0xFFFF0000));
    expect(small.pixelAt(59, 39), const ArgbColor(0xFF0000FF));
    expect(big.downscaled(1000), same(big));
  });

  test('rejects a buffer of the wrong size', () {
    expect(
      () => ScreenFrame(
        width: 2,
        height: 2,
        densityDpi: 160,
        rgba: Uint8List(15),
      ),
      throwsAssertionError,
    );
  });
}
