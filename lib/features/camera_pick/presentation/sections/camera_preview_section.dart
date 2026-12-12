import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/features/camera_pick/presentation/widgets/camera_message_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The preview filling the screen (cropped, centered: the reticle stays on
/// the frame's center), or why there is none.
class CameraPreviewSection extends StatelessWidget {
  const CameraPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CameraPickCubit>();
    return BlocBuilder<CameraPickCubit, CameraPickState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.controller != current.controller,
      builder: (context, state) {
        final controller = state.controller;
        if (state.status.isFailure) {
          return CameraMessageWidget(
            message: state.errorKey.tr(context),
            action: state.denied
                ? context.tr.cameraOpenSettings
                : context.tr.cameraRetry,
            onAction: state.denied ? cubit.openSettings : cubit.open,
          );
        }
        if (controller == null || !controller.value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }
        // previewSize is landscape (sensor); the phone is held upright.
        final size = controller.value.previewSize!;
        return ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: size.height,
              height: size.width,
              child: CameraPreview(controller),
            ),
          ),
        );
      },
    );
  }
}
