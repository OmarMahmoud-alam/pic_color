import 'package:pic_color/core/platform/overlay_window.dart';

abstract class BubblePositionLocalDataSource {
  /// Null until the bubble was moved once.
  BubblePosition? read();
  Future<void> write(BubblePosition position);
}
