import 'package:flutter/material.dart';

import 'package:pic_color/features/inspector/presentation/sections/frozen_frame_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/highlight_mask_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/inspector_listener_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/inspector_mode_section.dart';

/// The frozen screen and the active mode on it (FigCraft O2, O3).
class InspectorView extends StatelessWidget {
  const InspectorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const InspectorListenerSection(
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FrozenFrameSection(),
            HighlightMaskSection(),
            InspectorModeSection(),
          ],
        ),
      ),
    );
  }
}
