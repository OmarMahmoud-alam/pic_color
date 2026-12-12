import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// A label, a value in LTR and a copy icon; the whole row copies.
class CopyRowWidget extends StatelessWidget {
  const CopyRowWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onCopy,
    this.swatch,
    this.note,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;
  final ArgbColor? swatch;

  /// Small text under the value, e.g. the ΔE to a reference color.
  final String? note;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onCopy,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
        child: Row(
          children: [
            if (swatch != null) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(swatch!.value),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: context.colors.border),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.textStyles.hint),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    textDirection: TextDirection.ltr,
                    style: context.textStyles.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (note != null) Text(note!, style: context.textStyles.hint),
                ],
              ),
            ),
            Icon(Icons.copy_rounded, size: 18, color: context.colors.textHint),
          ],
        ),
      ),
    );
  }
}
