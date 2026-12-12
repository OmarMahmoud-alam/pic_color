import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/captured_screen.dart';
import 'package:pic_color/core/platform/photo_frame.dart';
import 'package:pic_color/features/home/data/models/requests/gallery_requests.dart';
import 'package:pic_color/features/home/domain/repositories/gallery_repository.dart';

/// F27. Android's photo picker needs no permission, and the original file
/// is read as is (no re-encode, so no color shift). The picker's cached
/// copy is deleted once decoded.
class GalleryRepositoryImpl implements GalleryRepository {
  GalleryRepositoryImpl([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<ApiResult<CapturedScreen?>> pick(PickGalleryImageRequest request) =>
      ErrorHandler.guard(() async {
        final file = await _picker.pickImage(source: ImageSource.gallery);
        if (file == null) return null;
        final Uint8List bytes;
        try {
          bytes = await file.readAsBytes();
        } finally {
          await _delete(file.path);
        }
        return CapturedScreen(
          frame: await PhotoFrame.fit(
            bytes,
            PhotoFrameRequest(
              width: request.width,
              height: request.height,
              densityDpi: request.densityDpi,
            ),
          ),
          sourcePackage: CapturedScreen.galleryPackage,
        );
      });

  static Future<void> _delete(String path) async {
    final copy = File(path);
    if (await copy.exists()) await copy.delete();
  }
}
