import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/camera_pick/presentation/cubit/camera_pick_cubit.dart';
import 'package:pic_color/features/camera_pick/presentation/views/camera_pick_view.dart';
import 'camera_pick_names.dart';

class CameraPickRouter {
  const CameraPickRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: CameraPickRouterNames.path,
      builder: (context, state) => BlocProvider(
        create: (_) => CameraPickCubit(sl())..open(),
        child: const CameraPickView(),
      ),
    ),
  ];
}
