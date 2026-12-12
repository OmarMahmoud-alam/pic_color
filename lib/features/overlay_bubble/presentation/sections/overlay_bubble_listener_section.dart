import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/inspector/router/inspector_names.dart';
import 'package:pic_color/features/overlay_bubble/presentation/cubit/overlay_bubble_cubit.dart';

/// Opens the inspector on a frozen frame, then returns to the bubble (or
/// captures again) when it closes.
class OverlayBubbleListenerSection extends StatelessWidget {
  const OverlayBubbleListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OverlayBubbleCubit, OverlayBubbleState>(
      listenWhen: (previous, current) =>
          previous.captureStatus != current.captureStatus &&
          current.captureStatus.isSuccess &&
          current.outcome!.isFrozen,
      listener: (context, state) async {
        final cubit = context.read<OverlayBubbleCubit>();
        final again = await context.push<bool>(
          InspectorRouterNames.path,
          extra: state.outcome!.screen,
        );
        if (again ?? false) {
          await cubit.captureAgain();
        } else {
          await cubit.dismiss();
        }
      },
      child: child,
    );
  }
}
