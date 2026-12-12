import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/color_format_requests.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/inspector/data/models/requests/picker_requests.dart';

/// The eyedropper (F03): the default format and the clipboard.
abstract class PickerRepository {
  Future<ApiResult<ColorFormat>> readFormat(ReadColorFormatRequest request);

  Future<ApiResult<void>> saveFormat(SaveColorFormatRequest request);

  Future<ApiResult<void>> copy(CopyColorRequest request);

  /// True when saved; false when it was a duplicate of the last 10 s.
  Future<ApiResult<bool>> save(SavePickRequest request);

  Future<ApiResult<void>> addHistory(PickHistoryRequest request);

  /// Does nothing while speech is off in the settings.
  Future<ApiResult<void>> speak(SpeakColorRequest request);
}
