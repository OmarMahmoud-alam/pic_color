import 'package:pic_color/core/color/color.dart';

class LoadColorDetailsRequest {
  const LoadColorDetailsRequest(this.color);

  final ArgbColor color;
}

class ReadDetailsFormatRequest {
  const ReadDetailsFormatRequest();
}

/// Saved colors offered for comparison (F19).
class CompareChoicesRequest {
  const CompareChoicesRequest({this.limit = 12});

  final int limit;
}

class CopyDetailRequest {
  const CopyDetailRequest(this.text);

  final String text;
}
