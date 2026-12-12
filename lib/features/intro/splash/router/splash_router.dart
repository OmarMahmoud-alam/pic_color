import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/Router/app_page_transitions.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/intro/splash/presentation/cubit/splash_cubit.dart';
import 'package:pic_color/features/intro/splash/presentation/views/splash_view.dart';
import 'splash_names.dart';

class SplashRouter {
  const SplashRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: SplashRouterNames.path,
      pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
        state,
        BlocProvider(
          create: (_) => SplashCubit(sl()),
          child: const SplashView(),
        ),
      ),
    ),
  ];
}
