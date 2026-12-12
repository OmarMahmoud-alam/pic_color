import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/Router/app_page_transitions.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/home/presentation/cubit/gallery_cubit.dart';
import 'package:pic_color/features/home/presentation/cubit/home_cubit.dart';
import 'package:pic_color/features/home/presentation/cubit/recent_colors_cubit.dart';
import 'package:pic_color/features/home/presentation/views/home_view.dart';
import 'home_names.dart';

class HomeRouter {
  const HomeRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: HomeRouterNames.path,
      pageBuilder: (context, state) => AppPageTransitions.forward(
        state,
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => HomeCubit(sl())..load()),
            BlocProvider(create: (_) => RecentColorsCubit(sl())..load()),
            BlocProvider(create: (_) => GalleryCubit(sl())),
          ],
          child: const HomeView(),
        ),
      ),
    ),
  ];
}
