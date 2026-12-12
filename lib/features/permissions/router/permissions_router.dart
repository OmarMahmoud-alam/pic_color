import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/Router/app_page_transitions.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:pic_color/features/permissions/presentation/views/permissions_view.dart';
import 'permissions_names.dart';

class PermissionsRouter {
  const PermissionsRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: PermissionsRouterNames.path,
      pageBuilder: (context, state) => AppPageTransitions.forward(
        state,
        BlocProvider(
          create: (_) => PermissionsCubit(sl())..load(),
          child: const PermissionsView(),
        ),
      ),
    ),
  ];
}
