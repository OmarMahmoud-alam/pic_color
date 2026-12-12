import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/features/export/data/models/requests/export_requests.dart';
import 'package:pic_color/features/export/domain/entities/export_source.dart';

abstract class ExportRepository {
  /// Null when the palette or collection was deleted meanwhile.
  Future<ApiResult<ExportSource?>> load(LoadExportRequest request);

  Future<ApiResult<void>> copy(CopyExportRequest request);

  Future<ApiResult<void>> shareText(ShareExportTextRequest request);

  Future<ApiResult<void>> shareImage(ShareExportImageRequest request);

  Future<ApiResult<void>> shareAse(ShareExportAseRequest request);
}
