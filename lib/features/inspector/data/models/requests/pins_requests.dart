import 'package:pic_color/core/color/color.dart';

/// The [count] main colors of [frame] and where each one sits (F10).
class LocatePinsRequest {
  const LocatePinsRequest({required this.frame, required this.count});

  final ScreenFrame frame;
  final int count;
}
