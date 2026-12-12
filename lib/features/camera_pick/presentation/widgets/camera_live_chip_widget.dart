import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The live hex (approximate: the preview stream) with the how-to hint.
class CameraLiveChipWidget extends StatelessWidget {
  const CameraLiveChipWidget({
    super.key,
    required this.hex,
    required this.hint,
  });

  final String? hex;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hex != null)
            Text(
              hex!,
              textDirection: TextDirection.ltr,
              style: context.textStyles.title.copyWith(color: Colors.white),
            ),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: context.textStyles.hint.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
