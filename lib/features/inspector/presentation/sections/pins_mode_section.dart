import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/pins_cubit.dart';
import 'package:pic_color/features/inspector/presentation/sections/highlight_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/mode_bar_section.dart';
import 'package:pic_color/features/inspector/presentation/sections/pins_layer_section.dart';
import 'package:pic_color/features/inspector/presentation/widgets/pins_footer_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Pins mode (F10): pins on the frame, the bar and highlight on top, a
/// short card at the bottom. Its provider is lazy, like the palette's.
class PinsModeSection extends StatelessWidget {
  const PinsModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final inspector = context.read<InspectorCubit>();
    return Stack(
      fit: StackFit.expand,
      children: [
        const PinsLayerSection(),
        SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(12),
            child: Column(
              children: [
                const ModeBarSection(),
                const Spacer(),
                // Low here, so the top of the screen keeps its pins.
                const HighlightBarSection(),
                const SizedBox(height: 8),
                BlocBuilder<PinsCubit, PinsState>(
                  buildWhen: (previous, current) =>
                      previous.status != current.status ||
                      previous.pins != current.pins,
                  builder: (context, state) => PinsFooterWidget(
                    message: state.messageKey.tr(context),
                    loading: state.status.isLoading || state.status.isInitial,
                    onCaptureAgain: inspector.requestCaptureAgain,
                    onClose: inspector.requestClose,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
