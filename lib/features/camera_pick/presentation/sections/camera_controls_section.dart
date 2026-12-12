import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/platform/photo_frame.dart';
import 'package:pic_color/features/camera_pick/data/models/requests/camera_requests.dart';
import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/features/camera_pick/presentation/widgets/camera_live_chip_widget.dart';
import 'package:pic_color/features/camera_pick/presentation/widgets/camera_reticle_widget.dart';
import 'package:pic_color/features/camera_pick/presentation/widgets/camera_shutter_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Over the preview: back, the reticle with the live color, and the
/// freeze button. Tapping anywhere on the preview freezes too.
class CameraControlsSection extends StatelessWidget {
  const CameraControlsSection({super.key});

  static FreezeCameraRequest _request(BuildContext context) {
    final view = View.of(context);
    return FreezeCameraRequest(
      PhotoFrameRequest(
        width: view.physicalSize.width.round(),
        height: view.physicalSize.height.round(),
        densityDpi: (view.devicePixelRatio * 160).round(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CameraPickCubit>();
    return BlocBuilder<CameraPickCubit, CameraPickState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.live != current.live ||
          previous.freezing != current.freezing,
      builder: (context, state) {
        if (!state.status.isSuccess) {
          return const SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: BackButton(color: Colors.white),
            ),
          );
        }
        void freeze() => unawaited(cubit.freeze(_request(context)));
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: freeze,
          child: Stack(
            children: [
              // On the screen's exact center (outside the safe area), as
              // the preview is: the frame's center is what is sampled.
              Center(child: CameraReticleWidget(color: state.live)),
              SafeArea(
                child: Stack(
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.topStart,
                      child: BackButton(color: Colors.white),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CameraLiveChipWidget(
                              hex: state.liveHex,
                              hint: context.tr.cameraHint,
                            ),
                            const SizedBox(height: 20),
                            CameraShutterWidget(
                              busy: state.freezing,
                              tooltip: context.tr.cameraFreeze,
                              onPressed: freeze,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
