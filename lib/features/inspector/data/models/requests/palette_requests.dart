import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/platform/captured_screen.dart';

/// The palette of [frame], off the UI isolate (F06): every distinct color
/// when [all], else the [maxColors] main ones (k-means++).
class ExtractPaletteRequest {
  const ExtractPaletteRequest({
    required this.frame,
    required this.maxColors,
    this.all = true,
  });

  final ScreenFrame frame;
  final int maxColors;
  final bool all;
}

/// Saves the whole palette of [screen].
class SaveScreenPaletteRequest {
  const SaveScreenPaletteRequest({
    required this.screen,
    required this.swatches,
  });

  final CapturedScreen screen;
  final List<PaletteSwatch> swatches;
}

/// Saves one swatch of the palette as a color.
class SaveSwatchRequest {
  const SaveSwatchRequest({required this.screen, required this.color});

  final CapturedScreen screen;
  final ArgbColor color;
}
