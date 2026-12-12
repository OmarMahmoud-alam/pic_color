import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_spectrum_mark.dart';

/// The floating bubble (FigCraft O1). Touches are handled natively (drag and
/// tap), so this widget only paints.
class BubbleWidget extends StatelessWidget {
  const BubbleWidget({super.key, this.size = 56});

  /// `settings.bubbleSize` in dp: 48, 56 or 64.
  final double size;

  @override
  Widget build(BuildContext context) =>
      AppSpectrumMark(size: size, shadow: true);
}
