import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/camera_pick/router/camera_pick_names.dart';
import 'package:pic_color/features/home/data/models/requests/gallery_requests.dart';
import 'package:pic_color/features/home/presentation/cubit/gallery_cubit.dart';
import 'package:pic_color/features/home/presentation/widgets/gallery_card_widget.dart';
import 'package:pic_color/features/inspector/router/inspector_names.dart';
import 'package:pic_color/translate/translate.dart';

/// F27: a gallery photo in the same inspector as a screen capture; F26:
/// the camera, which opens its frozen frames there too. Its
/// "capture again" opens the picker for another photo.
class GallerySection extends StatelessWidget {
  const GallerySection({super.key});

  static PickGalleryImageRequest _request(BuildContext context) {
    final view = View.of(context);
    return PickGalleryImageRequest(
      width: view.physicalSize.width.round(),
      height: view.physicalSize.height.round(),
      densityDpi: (view.devicePixelRatio * 160).round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GalleryCubit>();
    return BlocConsumer<GalleryCubit, GalleryState>(
      listenWhen: (previous, current) =>
          previous.openId != current.openId && current.screen != null ||
          previous.status != current.status && current.status.isFailure,
      listener: (context, state) async {
        if (state.status.isFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.tr.homeGalleryFailed)));
          return;
        }
        final request = _request(context);
        final again = await context.push<bool>(
          InspectorRouterNames.path,
          extra: state.screen,
        );
        cubit.opened();
        if (again ?? false) unawaited(cubit.pick(request));
      },
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => GalleryCardWidget(
        title: context.tr.homeGalleryTitle,
        hint: context.tr.homeGalleryHint,
        action: context.tr.homeGalleryOpen,
        loading: state.status.isLoading,
        onOpen: () => unawaited(cubit.pick(_request(context))),
        cameraAction: context.tr.homeCameraOpen,
        onCamera: () => unawaited(context.push(CameraPickRouterNames.path)),
      ),
    );
  }
}
