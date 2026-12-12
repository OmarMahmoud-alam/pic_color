import 'package:pic_color/core/general/safe_cubit.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/features/intro/splash/data/models/requests/splash_request.dart';
import 'package:pic_color/features/intro/splash/domain/use_cases/get_start_destination_use_case.dart';

part 'splash_state.dart';

class SplashCubit extends SafeCubit<SplashState> {
  SplashCubit(this._getStartDestinationUseCase) : super(const SplashState());

  final GetStartDestinationUseCase _getStartDestinationUseCase;

  Future<void> decideStartDestination() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final destination = await _getStartDestinationUseCase(
      const SplashRequest(),
    );
    emit(
      state.copyWith(status: RequestStatus.success, destination: destination),
    );
  }
}
