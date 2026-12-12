import 'package:flutter/material.dart';

import 'package:pic_color/features/overlay_bubble/presentation/sections/bubble_section.dart';
import 'package:pic_color/features/overlay_bubble/presentation/sections/overlay_bubble_listener_section.dart';
import 'package:pic_color/features/overlay_bubble/presentation/sections/capture_notice_section.dart';

/// Root route of the overlay engine. Transparent: while collapsed only the
/// bubble is painted, the rest of the window shows the app underneath.
class OverlayBubbleView extends StatelessWidget {
  const OverlayBubbleView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Material(
      type: MaterialType.transparency,
      child: OverlayBubbleListenerSection(
        child: Stack(
          fit: StackFit.expand,
          children: [BubbleSection(), CaptureNoticeSection()],
        ),
      ),
    );
  }
}
