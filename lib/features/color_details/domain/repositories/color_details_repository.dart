import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/color_details/data/models/requests/color_details_requests.dart';
import 'package:pic_color/features/color_details/domain/entities/color_details.dart';

abstract class ColorDetailsRepository {
  Future<ApiResult<ColorDetails>> details(LoadColorDetailsRequest request);

  Future<ApiResult<ColorFormat>> format(ReadDetailsFormatRequest request);

  Future<ApiResult<List<ArgbColor>>> compareChoices(
    CompareChoicesRequest request,
  );

  Future<ApiResult<void>> copy(CopyDetailRequest request);
}
