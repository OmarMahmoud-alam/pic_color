import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/bubble_appearance_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/widgets/bubble_widget.dart';

/// The bubble, centered in the bubble-sized window. Hidden whenever the
/// window is expanded for something else, so it never flashes full-screen.
class BubbleSection extends StatelessWidget {
  const BubbleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<OverlayBubbleCubit, OverlayBubbleState, bool>(
      selector: (state) => state.showsBubble,
      builder: (context, visible) => visible
          ? BlocBuilder<BubbleAppearanceCubit, BubbleSize>(
              builder: (context, size) =>
                  Center(child: BubbleWidget(size: size.dp.toDouble())),
            )
          : const SizedBox.shrink(),
    );
  }
}
