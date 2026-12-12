import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/features/inspector/router/inspector_names.dart';
import 'package:pic_color/translate/translate.dart';

/// A frozen frame opens in the inspector; back from it, the camera starts
/// again. A failed freeze shows a message.
class CameraListenerSection extends StatelessWidget {
  const CameraListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CameraPickCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<CameraPickCubit, CameraPickState>(
          listenWhen: (previous, current) =>
              previous.failedId != current.failedId,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr.cameraFreezeFailed)),
              ),
        ),
        BlocListener<CameraPickCubit, CameraPickState>(
          listenWhen: (previous, current) =>
              previous.openId != current.openId && current.screen != null,
          listener: (context, state) async {
            await context.push<bool>(
              InspectorRouterNames.path,
              extra: state.screen,
            );
            if (context.mounted) unawaited(cubit.open());
          },
        ),
      ],
      child: child,
    );
  }
}
