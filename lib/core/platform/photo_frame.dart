import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pic_color/core/color/screen_frame.dart';

/// A photo (gallery F27, camera F26) as a [ScreenFrame] the inspector can
/// open: fitted, uncropped, into a screen of this many physical pixels.
class PhotoFrameRequest {
  const PhotoFrameRequest({
    required this.width,
    required this.height,
    required this.densityDpi,
  });

  final int width;
  final int height;
  final int densityDpi;
}

abstract final class PhotoFrame {
  /// Decodes at most the screen's size, then centers it on a screen-sized,
  /// transparent frame (the inspector maps the frame 1:1 to the screen).
  static Future<ScreenFrame> fit(
    Uint8List bytes,
    PhotoFrameRequest request,
  ) async {
    final screenW = request.width.toDouble();
    final screenH = request.height.toDouble();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final scale = [
      screenW / descriptor.width,
      screenH / descriptor.height,
    ].reduce((a, b) => a < b ? a : b);
    final width = (descriptor.width * scale).round();
    final height = (descriptor.height * scale).round();
    final codec = await descriptor.instantiateCodec(
      targetWidth: width,
      targetHeight: height,
    );
    final photo = (await codec.getNextFrame()).image;
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();

    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImage(
      photo,
      ui.Offset((screenW - width) / 2, (screenH - height) / 2),
      ui.Paint()..filterQuality = ui.FilterQuality.none,
    );
    photo.dispose();
    final canvas = await recorder.endRecording().toImage(
      request.width,
      request.height,
    );
    final data = await canvas.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    canvas.dispose();
    return ScreenFrame(
      width: request.width,
      height: request.height,
      densityDpi: request.densityDpi,
      rgba: data!.buffer.asUint8List(),
    );
  }
}
