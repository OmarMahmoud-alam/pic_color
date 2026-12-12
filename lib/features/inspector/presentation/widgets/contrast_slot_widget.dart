import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// One side of the check: its role, swatch and code.
class ContrastSlotWidget extends StatelessWidget {
  const ContrastSlotWidget({
    super.key,
    required this.title,
    required this.color,
    required this.hex,
    this.hint,
  });

  final String title;
  final ArgbColor color;
  final String hex;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Color(color.opaque.value),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: context.colors.border),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textStyles.hint.copyWith(fontSize: 12),
              ),
              Text(
                hex,
                textDirection: TextDirection.ltr,
                style: context.textStyles.label,
              ),
              if (hint != null)
                Text(
                  hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.hint.copyWith(fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
