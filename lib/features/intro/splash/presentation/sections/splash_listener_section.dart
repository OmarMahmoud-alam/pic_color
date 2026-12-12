import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/home/router/home_names.dart';
import 'package:pic_color/features/intro/onboarding/router/onboarding_names.dart';
import 'package:pic_color/features/intro/splash/domain/use_cases/get_start_destination_use_case.dart';
import 'package:pic_color/features/intro/splash/presentation/cubit/splash_cubit.dart';
import 'package:pic_color/features/permissions/router/permissions_names.dart';

class SplashListenerSection extends StatelessWidget {
  const SplashListenerSection({super.key, required this.child});

  final Widget child;

  static String _routeFor(StartDestination destination) =>
      switch (destination) {
        StartDestination.onboarding => OnboardingRouterNames.path,
        StartDestination.permissions => PermissionsRouterNames.path,
        StartDestination.home => HomeRouterNames.path,
      };

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (previous, current) =>
          current.status.isSuccess && !previous.status.isSuccess,
      listener: (context, state) => context.go(_routeFor(state.destination!)),
      child: child,
    );
  }
}
