import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/inspector/domain/entities/inspector_mode.dart';
import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';

/// Pops the inspector once the cubit sets an exit (the pop result tells the
/// bubble whether to capture again). Leaving a mode ends what belongs to it:
/// the eyedropper has no highlight, the other modes no contrast check.
class InspectorListenerSection extends StatelessWidget {
  const InspectorListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<InspectorCubit, InspectorState>(
          listenWhen: (previous, current) =>
              previous.exit == null && current.exit != null,
          listener: (context, state) =>
              context.pop(state.exit == InspectorExit.captureAgain),
        ),
        BlocListener<InspectorCubit, InspectorState>(
          listenWhen: (previous, current) => previous.mode != current.mode,
          listener: (context, state) {
            if (state.mode == InspectorMode.picker) {
              context.read<HighlightCubit>().clear();
            } else {
              context.read<ContrastCubit>().stop();
            }
          },
        ),
      ],
      child: child,
    );
  }
}
