/// Where the loupe sits for a finger at ([x], [y]), in logical pixels.
///
/// Above the finger with a [gap] so the finger never covers it; below when
/// there is no room above (under the status bar); always fully on screen
/// sideways (F03).
abstract final class LoupePlacement {
  static ({double left, double top}) place({
    required double x,
    required double y,
    required double size,
    required double gap,
    required double screenWidth,
    required double topLimit,
  }) {
    final above = y - gap - size;
    final top = above >= topLimit ? above : y + gap;
    final maxLeft = screenWidth - size;
    final left = (x - size / 2).clamp(0, maxLeft < 0 ? 0 : maxLeft);
    return (left: left.toDouble(), top: top);
  }
}
