import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/features/intro/onboarding/data/models/requests/onboarding_request.dart';
import 'package:pic_color/features/intro/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:pic_color/features/intro/onboarding/presentation/cubit/onboarding_page_content.dart';

part 'onboarding_state.dart';

/// `currentPage` is the source of truth; the carousel section follows it.
class OnboardingCubit extends SafeCubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  void pageChanged(int index) {
    if (index == state.currentPage) return;
    emit(state.copyWith(currentPage: index));
  }

  void next() {
    if (state.isLastPage) return;
    emit(state.copyWith(currentPage: state.currentPage + 1));
  }

  Future<void> complete() async {
    if (state.status.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));
    await _repository.completeOnboarding(const OnboardingRequest());
    emit(state.copyWith(status: RequestStatus.success));
  }
}
