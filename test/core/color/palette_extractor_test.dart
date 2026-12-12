import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';

import 'frame_fixtures.dart';

void main() {
  test('flat UI: exact colors and shares, largest first', () {
    final frame = bandsFrame([
      (0xFFF5F8FA, 50),
      (0xFF1DA1F2, 25),
      (0xFF14171A, 15),
      (0xFFE0245E, 10),
    ]);
    final swatches = PaletteExtractor.extract(PaletteRequest(frame: frame));
    expect(swatches.map((s) => s.color.value), [
      0xFFF5F8FA,
      0xFF1DA1F2,
      0xFF14171A,
      0xFFE0245E,
    ]);
    expect(swatches.map((s) => s.share), [0.5, 0.25, 0.15, 0.1]);
  });

  test('more colors than k: clusters report their most frequent pixel', () {
    final frame = bandsFrame([
      (0xFF1DA1F2, 40),
      (0xFF1EA2F2, 4), // ΔE < 1 from the blue above
      (0xFFFFFFFF, 30),
      (0xFFFEFEFE, 6),
      (0xFF14171A, 20),
    ]);
    final swatches = PaletteExtractor.extract(
      PaletteRequest(frame: frame, maxColors: 3),
    );
    expect(swatches.map((s) => s.color.value), [
      0xFF1DA1F2,
      0xFFFFFFFF,
      0xFF14171A,
    ]);
    expect(swatches.map((s) => s.share), [0.44, 0.36, 0.2]);
  });

  test('near-identical colors are merged even when k allows them', () {
    final frame = bandsFrame([(0xFF1DA1F2, 70), (0xFF1EA2F2, 30)]);
    final swatches = PaletteExtractor.extract(PaletteRequest(frame: frame));
    expect(swatches, [
      const PaletteSwatch(color: ArgbColor(0xFF1DA1F2), share: 1),
    ]);
  });

  test('deterministic: same frame, same palette', () {
    final frame = bandsFrame([
      for (var i = 0; i < 40; i++) (0xFF000000 | (i * 0x061A2B), 3 + i % 5),
    ]);
    final request = PaletteRequest(frame: frame, maxColors: 6);
    expect(
      PaletteExtractor.extract(request),
      PaletteExtractor.extract(request),
    );
    expect(PaletteExtractor.extract(request).length, lessThanOrEqualTo(6));
  });

  test('a full 1080×2400 noisy screen takes well under a second', () {
    final random = math.Random(7);
    final rgba = Uint8List(1080 * 2400 * 4);
    for (var i = 0; i < rgba.length; i += 4) {
      rgba[i] = random.nextInt(256);
      rgba[i + 1] = random.nextInt(256);
      rgba[i + 2] = random.nextInt(256);
      rgba[i + 3] = 255;
    }
    final frame = ScreenFrame(
      width: 1080,
      height: 2400,
      densityDpi: 420,
      rgba: rgba,
    );
    final watch = Stopwatch()..start();
    final swatches = PaletteExtractor.extract(
      PaletteRequest(frame: frame.downscaled(256), maxColors: 12),
    );
    watch.stop();
    expect(swatches, isNotEmpty);
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });

  group('distinct colors', () {
    test('keeps a small color k-means would swallow', () {
      final frame = bandsFrame([
        (0xFFFFFFFF, 6000),
        (0xFF14171A, 3000),
        (0xFF1DA1F2, 900),
        (0xFFE0245E, 60), // a small red badge
        (0xFF17BF63, 40), // a small green dot
      ]);
      final colors = PaletteExtractor.distinct(
        DistinctColorsRequest(frame: frame),
      ).map((s) => s.color.value);
      expect(colors, [
        0xFFFFFFFF,
        0xFF14171A,
        0xFF1DA1F2,
        0xFFE0245E,
        0xFF17BF63,
      ]);
      final top4 = PaletteExtractor.extract(
        PaletteRequest(frame: frame, maxColors: 4),
      ).map((s) => s.color.value);
      expect(top4, isNot(contains(0xFF17BF63)));
    });

    test('shades merge into the common color; edge noise is dropped', () {
      final frame = bandsFrame([
        (0xFF1DA1F2, 5000),
        (0xFF22A5F2, 800), // ΔE < 8: the same blue, anti-aliased
        (0xFFFFFFFF, 4199),
        (0xFF7F3F00, 1), // one stray pixel
      ]);
      final swatches = PaletteExtractor.distinct(
        DistinctColorsRequest(frame: frame),
      );
      expect(swatches.map((s) => s.color.value), [0xFF1DA1F2, 0xFFFFFFFF]);
      expect(swatches.first.share, closeTo(0.58, 0.001));
    });

    test('stops at maxColors, rarest left out', () {
      final frame = bandsFrame([
        for (var i = 0; i < 10; i++) (0xFF000000 | (i * 0x1A0000), 100 - i),
      ]);
      final swatches = PaletteExtractor.distinct(
        DistinctColorsRequest(frame: frame, maxColors: 3, mergeDistance: 1),
      );
      expect(swatches.map((s) => s.color.value), [
        0xFF000000,
        0xFF1A0000,
        0xFF340000,
      ]);
    });

    test('a 720px noisy frame takes well under a second', () {
      final random = math.Random(7);
      final rgba = Uint8List(1080 * 2400 * 4);
      for (var i = 0; i < rgba.length; i += 4) {
        rgba[i] = random.nextInt(256);
        rgba[i + 1] = random.nextInt(256);
        rgba[i + 2] = random.nextInt(256);
        rgba[i + 3] = 255;
      }
      final frame = ScreenFrame(
        width: 1080,
        height: 2400,
        densityDpi: 420,
        rgba: rgba,
      );
      final watch = Stopwatch()..start();
      PaletteExtractor.distinct(
        DistinctColorsRequest(frame: frame.downscaled(720)),
      );
      watch.stop();
      expect(watch.elapsedMilliseconds, lessThan(1000));
    });
  });
}
