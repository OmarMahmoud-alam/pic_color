part of 'gallery_cubit.dart';

class GalleryState {
  const GalleryState({
    this.status = RequestStatus.initial,
    this.screen,
    this.openId = 0,
  });

  final RequestStatus status;

  /// The photo to open; [openId] changes once per photo.
  final CapturedScreen? screen;
  final int openId;

  GalleryState copyWith({
    RequestStatus? status,
    CapturedScreen? screen,
    int? openId,
  }) {
    return GalleryState(
      status: status ?? this.status,
      screen: screen ?? this.screen,
      openId: openId ?? this.openId,
    );
  }
}
