import 'package:pic_color/core/color/color.dart';

/// Exactly one of the three is set (see `ExportRouterNames`).
class LoadExportRequest {
  const LoadExportRequest({this.paletteId, this.collectionId, this.seed});

  final int? paletteId;
  final int? collectionId;
  final ArgbColor? seed;
}

class CopyExportRequest {
  const CopyExportRequest(this.text);

  final String text;
}

class ShareExportTextRequest {
  const ShareExportTextRequest(this.text);

  final String text;
}

/// The palette drawn as labelled bars (F16).
class ShareExportImageRequest {
  const ShareExportImageRequest(this.palette);

  final ExportPalette palette;
}

/// The palette as an Adobe Swatch Exchange file (F33).
class ShareExportAseRequest {
  const ShareExportAseRequest(this.palette);

  final ExportPalette palette;
}
