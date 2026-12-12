import 'package:flutter/material.dart';

import 'package:pic_color/features/inspector/presentation/sections/mode_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/tools_layer_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/tools_panel_section.dart';

/// Tools mode (F21–F23): the drawing layer, the mode bar and the card.
class ToolsModeSection extends StatelessWidget {
  const ToolsModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        ToolsLayerSection(),
        SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.all(12),
            child: Column(
              children: [ModeBarSection(), Spacer(), ToolsPanelSection()],
            ),
          ),
        ),
      ],
    );
  }
}
