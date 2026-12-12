import 'package:image_picker/image_picker.dart';

/// Wraps device camera/gallery access. Called only from the data layer (see
/// the Order Details feature's repository) — never directly from
/// presentation.
abstract class MediaPickerService {
  /// Returns the picked image's local file path, or `null` if the user
  /// cancelled.
  Future<String?> pickImage({required bool fromCamera});
}

class MediaPickerServiceImpl implements MediaPickerService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pickImage({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    return file?.path;
  }
}
