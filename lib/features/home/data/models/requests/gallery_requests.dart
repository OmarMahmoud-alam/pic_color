/// Opens a gallery photo fitted into a screen of this many physical pixels.
class PickGalleryImageRequest {
  const PickGalleryImageRequest({
    required this.width,
    required this.height,
    required this.densityDpi,
  });

  final int width;
  final int height;
  final int densityDpi;
}
