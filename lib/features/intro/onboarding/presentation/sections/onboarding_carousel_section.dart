import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/animation/app_motion.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_page_content.dart';
import 'package:pic_color/features/intro/onboarding/presentation/widgets/onboarding_illustration_page.dart';

/// Owns the [PageController]; swipes report to the cubit, cubit page changes animate it.
class OnboardingCarouselSection extends StatefulWidget {
  const OnboardingCarouselSection({super.key});

  @override
  State<OnboardingCarouselSection> createState() =>
      _OnboardingCarouselSectionState();
}

class _OnboardingCarouselSectionState extends State<OnboardingCarouselSection> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int page) {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == page) return;
    _pageController.animateToPage(
      page,
      duration: AppMotion.medium,
      curve: AppMotion.gentle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.currentPage != current.currentPage,
      listener: (context, state) => _animateTo(state.currentPage),
      child: PageView.builder(
        controller: _pageController,
        itemCount: onboardingPages.length,
        onPageChanged: context.read<OnboardingCubit>().pageChanged,
        itemBuilder: (context, index) {
          return OnboardingIllustrationPage(content: onboardingPages[index]);
        },
      ),
    );
  }
}
