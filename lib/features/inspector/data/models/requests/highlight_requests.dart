import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/features/inspector/domain/entities/mask_field.dart';

/// How far each pixel of [frame] is from [target] (F11); once per color.
class BuildMaskRequest {
  const BuildMaskRequest({required this.frame, required this.target});

  final ScreenFrame frame;
  final ArgbColor target;
}

/// The dimming layer of [field] for one threshold.
class RenderMaskRequest {
  const RenderMaskRequest({required this.field, required this.threshold});

  final MaskField field;
  final double threshold;
}
