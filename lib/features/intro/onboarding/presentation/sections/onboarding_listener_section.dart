import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/home/router/home_names.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_cubit.dart';

class OnboardingListenerSection extends StatelessWidget {
  const OnboardingListenerSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          !previous.status.isSuccess && current.status.isSuccess,
      listener: (context, state) => context.go(HomeRouterNames.path),
      child: child,
    );
  }
}
