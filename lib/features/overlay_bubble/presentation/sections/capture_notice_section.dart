import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';
import 'package:pic_color/features/overlay_bubble/presentation/widgets/capture_notice_widget.dart';

/// Blank frame (FR-015), declined consent or failed capture.
class CaptureNoticeSection extends StatelessWidget {
  const CaptureNoticeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OverlayBubbleCubit, OverlayBubbleState>(
      buildWhen: (previous, current) =>
          previous.notice != current.notice ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        final notice = state.notice;
        if (notice == null) return const SizedBox.shrink();
        final cubit = context.read<OverlayBubbleCubit>();
        return CaptureNoticeWidget(
          notice: notice,
          errorKey: state.errorMessage,
          onRetry: cubit.captureAgain,
          onClose: cubit.dismiss,
        );
      },
    );
  }
}
