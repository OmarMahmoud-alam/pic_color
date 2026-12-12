import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/Router/app_page_transitions.dart';
import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:pic_color/features/intro/onboarding/presentation/views/onboarding_view.dart';
import 'onboarding_names.dart';

class OnboardingRouter {
  const OnboardingRouter._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: OnboardingRouterNames.path,
      pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
        state,
        BlocProvider(
          create: (_) => OnboardingCubit(sl()),
          child: const OnboardingView(),
        ),
      ),
    ),
  ];
}
