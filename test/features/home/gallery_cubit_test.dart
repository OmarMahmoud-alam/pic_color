import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/screen_frame.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/features/home/data/models/requests/gallery_requests.dart';
import 'package:pic_color/features/home/domain/repositories/gallery_repository.dart';
import 'package:pic_color/features/home/presentation/cubit/gallery_cubit.dart';

class _FakeGallery implements GalleryRepository {
  final List<ApiResult<CapturedScreen?>> replies = [];

  @override
  Future<ApiResult<CapturedScreen?>> pick(
    PickGalleryImageRequest request,
  ) async => replies.removeAt(0);
}

const _request = PickGalleryImageRequest(
  width: 10,
  height: 10,
  densityDpi: 420,
);

void main() {
  test('a photo opens once; cancel and failure open nothing', () async {
    final screen = CapturedScreen(
      frame: ScreenFrame(
        width: 1,
        height: 1,
        densityDpi: 420,
        rgba: Uint8List(4),
      ),
      sourcePackage: CapturedScreen.galleryPackage,
    );
    final repo = _FakeGallery()
      ..replies.addAll([
        const ApiResult.success(null),
        ApiResult.success(screen),
        const ApiResult.failure(PlatformFailure()),
      ]);
    final cubit = GalleryCubit(repo);

    await cubit.pick(_request);
    expect(cubit.state.status.isInitial, isTrue);
    expect(cubit.state.openId, 0);

    await cubit.pick(_request);
    expect(cubit.state.screen, same(screen));
    expect(cubit.state.openId, 1);
    cubit.opened();
    expect(cubit.state.screen, isNull);
    expect(cubit.state.openId, 1);

    await cubit.pick(_request);
    expect(cubit.state.status.isFailure, isTrue);
    expect(cubit.state.openId, 1);
    await cubit.close();
  });
}
