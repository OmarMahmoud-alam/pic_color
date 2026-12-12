import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/inspector/presentation/cubit/inspector_cubit.dart';

/// The frozen frame, 1:1 with the screen. Reports the gate timing after the
/// first frame drawn at full size.
class FrozenFrameSection extends StatelessWidget {
  const FrozenFrameSection({super.key});

  /// Below this the window is still bubble-sized (expand not applied yet).
  static const double _minExpandedSide = 200;

  @override
  Widget build(BuildContext context) {
    final fullSize = MediaQuery.sizeOf(context).shortestSide > _minExpandedSide;
    return BlocBuilder<InspectorCubit, InspectorState>(
      buildWhen: (previous, current) => previous.image != current.image,
      builder: (context, state) {
        final image = state.image;
        if (image == null) return const SizedBox.expand();
        if (fullSize) {
          final cubit = context.read<InspectorCubit>();
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => cubit.frameShown(),
          );
        }
        return RawImage(image: image, fit: BoxFit.fill);
      },
    );
  }
}
