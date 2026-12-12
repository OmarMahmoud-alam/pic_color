import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// "From a photo or the camera" card with its two buttons.
class GalleryCardWidget extends StatelessWidget {
  const GalleryCardWidget({
    super.key,
    required this.title,
    required this.hint,
    required this.action,
    required this.loading,
    required this.onOpen,
    required this.cameraAction,
    required this.onCamera,
  });

  final String title;
  final String hint;
  final String action;
  final bool loading;
  final VoidCallback onOpen;
  final String cameraAction;
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.textStyles.title),
                      const SizedBox(height: 4),
                      Text(hint, style: context.textStyles.hint),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: loading ? null : onOpen,
                    icon: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image_outlined),
                    label: Text(action),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(cameraAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
