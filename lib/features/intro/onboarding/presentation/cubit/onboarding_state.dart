part of 'onboarding_cubit.dart';

class OnboardingState {
  final RequestStatus status;
  final int currentPage;

  const OnboardingState({
    this.status = RequestStatus.initial,
    this.currentPage = 0,
  });

  bool get isLastPage => currentPage == onboardingPages.length - 1;

  OnboardingState copyWith({RequestStatus? status, int? currentPage}) {
    return OnboardingState(
      status: status ?? this.status,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}
