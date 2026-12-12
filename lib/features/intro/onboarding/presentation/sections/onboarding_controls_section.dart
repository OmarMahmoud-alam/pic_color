import 'package:pic_color/translate/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_page_content.dart';
import 'package:pic_color/features/intro/onboarding/presentation/widgets/onboarding_dots_indicator.dart';
import 'package:pic_color/features/intro/onboarding/presentation/widgets/onboarding_nav_row.dart';
import 'package:pic_color/features/intro/onboarding/presentation/widgets/onboarding_pill_button.dart';

class OnboardingControlsSection extends StatelessWidget {
  const OnboardingControlsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocSelector<OnboardingCubit, OnboardingState, int>(
          selector: (state) => state.currentPage,
          builder: (context, currentPage) => OnboardingDotsIndicator(
            current: currentPage,
            total: onboardingPages.length,
          ),
        ),
        const SizedBox(height: 40),
        BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: (previous, current) =>
              previous.isLastPage != current.isLastPage,
          builder: (context, state) {
            return state.isLastPage
                ? OnboardingPillButton(
                    label: context.tr.onboardingLogin,
                    fullWidth: true,
                    onTap: cubit.complete,
                  )
                : OnboardingNavRow(
                    skipLabel: context.tr.onboardingSkip,
                    nextLabel: context.tr.onboardingNext,
                    onSkip: cubit.complete,
                    onNext: cubit.next,
                  );
          },
        ),
      ],
    );
  }
}
