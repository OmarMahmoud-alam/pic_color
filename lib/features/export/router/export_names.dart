import 'package:pic_color/core/color/color.dart';

/// `/export?palette=ID`, `?collection=ID` or `?seed=AARRGGBB` (F15, F16, F20).
class ExportRouterNames {
  const ExportRouterNames._();

  static const String path = '/export';

  static String palette(int id) => '$path?palette=$id';

  static String collection(int id) => '$path?collection=$id';

  static String seed(ArgbColor color) =>
      '$path?seed=${color.value.toRadixString(16)}';
}
