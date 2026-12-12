import 'package:logging/logging.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/general/safe_cubit.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/home/data/models/requests/gallery_requests.dart';
import 'package:pic_color/features/home/domain/repositories/gallery_repository.dart';

part 'gallery_state.dart';

/// Opens a gallery photo in the inspector (F27).
class GalleryCubit extends SafeCubit<GalleryState> {
  GalleryCubit(this._repository) : super(const GalleryState());

  static final Logger _logger = Logger('GalleryCubit');

  final GalleryRepository _repository;

  Future<void> pick(PickGalleryImageRequest request) async {
    if (state.status.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _repository.pick(request);
    result.fold(
      onSuccess: (screen) {
        if (screen == null) {
          emit(state.copyWith(status: RequestStatus.initial));
          return;
        }
        emit(
          GalleryState(
            status: RequestStatus.success,
            screen: screen,
            openId: state.openId + 1,
          ),
        );
      },
      onFailure: (failure) {
        _logger.warning('Opening the photo failed: ${failure.message}');
        emit(state.copyWith(status: RequestStatus.failure));
      },
    );
  }

  /// The inspector is open: drop the frame so it is not kept twice.
  void opened() => emit(GalleryState(openId: state.openId));
}
