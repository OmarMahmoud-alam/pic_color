import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/sections/palette_mode_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/picker_controls_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/pins_mode_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/picker_loupe_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/picker_touch_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/tools_mode_section.dart';

/// The layers of the active mode, above the frozen frame.
class InspectorModeSection extends StatelessWidget {
  const InspectorModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InspectorCubit, InspectorState>(
      buildWhen: (previous, current) => previous.mode != current.mode,
      builder: (context, state) => switch (state.mode) {
        InspectorMode.palette => const PaletteModeSection(),
        InspectorMode.pins => const PinsModeSection(),
        InspectorMode.tools => const ToolsModeSection(),
        _ => const Stack(
          fit: StackFit.expand,
          children: [
            PickerTouchSection(),
            PickerControlsSection(),
            // Last, so the card never hides it; it ignores touches.
            PickerLoupeSection(),
          ],
        ),
      },
    );
  }
}
