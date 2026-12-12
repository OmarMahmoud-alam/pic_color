import 'package:pic_color/core/cache/local_storage.dart';
import 'package:pic_color/core/platform/overlay_window.dart';
import 'bubble_position_local_data_source.dart';

/// Keys from docs/DATA.md: `overlay.bubbleX` / `overlay.bubbleY`, fractions
/// of the range the bubble can move in.
class BubblePositionLocalDataSourceImpl
    implements BubblePositionLocalDataSource {
  BubblePositionLocalDataSourceImpl(this._storage);

  static const String xKey = 'overlay.bubbleX';
  static const String yKey = 'overlay.bubbleY';
  final LocalStorage _storage;

  @override
  BubblePosition? read() {
    final x = double.tryParse(_storage.readString(xKey) ?? '');
    final y = double.tryParse(_storage.readString(yKey) ?? '');
    if (x == null || y == null) return null;
    return BubblePosition(x.clamp(0, 1), y.clamp(0, 1));
  }

  @override
  Future<void> write(BubblePosition position) async {
    await _storage.writeString(xKey, position.x.toString());
    await _storage.writeString(yKey, position.y.toString());
  }
}
