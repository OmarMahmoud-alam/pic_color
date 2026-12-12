import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/features/camera_pick/presentation/sections/camera_controls_section.dart';
import 'package:pic_color/features/camera_pick/presentation/sections/camera_listener_section.dart';
import 'package:pic_color/features/camera_pick/presentation/sections/camera_preview_section.dart';

/// F26. The camera is released while the app is in the background and
/// started again when it comes back.
class CameraPickView extends StatefulWidget {
  const CameraPickView({super.key});

  @override
  State<CameraPickView> createState() => _CameraPickViewState();
}

class _CameraPickViewState extends State<CameraPickView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final cubit = context.read<CameraPickCubit>();
    final onTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (lifecycle == AppLifecycleState.inactive) {
      unawaited(cubit.pause());
    } else if (lifecycle == AppLifecycleState.resumed && onTop) {
      unawaited(cubit.resume());
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: CameraListenerSection(
        child: Stack(
          fit: StackFit.expand,
          children: [CameraPreviewSection(), CameraControlsSection()],
        ),
      ),
    );
  }
}
