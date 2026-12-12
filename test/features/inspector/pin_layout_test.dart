import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/features/inspector/domain/entities/pin_layout.dart';

void main() {
  test('far pins stay on their anchors', () {
    final placed = PinLayout.spread(
      anchors: const [(100, 100), (300, 300)],
      minGap: 48,
      width: 400,
      height: 800,
    );
    expect(placed.any((p) => p.moved), isFalse);
  });

  test('close pins never overlap; a moved one still points home', () {
    final anchors = [for (var i = 0; i < 6; i++) (200.0 + i * 5, 400.0)];
    final placed = PinLayout.spread(
      anchors: anchors,
      minGap: 48,
      width: 400,
      height: 800,
    );
    for (var i = 0; i < placed.length; i++) {
      for (var j = i + 1; j < placed.length; j++) {
        final dx = placed[i].x - placed[j].x;
        final dy = placed[i].y - placed[j].y;
        expect(dx * dx + dy * dy, greaterThanOrEqualTo(48 * 48 - 1e-6));
      }
      expect((placed[i].anchorX, placed[i].anchorY), anchors[i]);
    }
    expect(placed.first.moved, isFalse);
    expect(placed.skip(1).every((p) => p.moved), isTrue);
  });

  test('an anchor under a card gets a marker below it, pointing back', () {
    final placed = PinLayout.spread(
      anchors: const [(200, 40)],
      minGap: 48,
      width: 400,
      height: 800,
      top: 120,
      bottom: 700,
    ).single;
    expect(placed.y, greaterThanOrEqualTo(120));
    expect(placed.moved, isTrue);
    expect((placed.anchorX, placed.anchorY), (200, 40));
  });
}
