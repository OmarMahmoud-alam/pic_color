import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The file text, monospace, scrolls both ways, selectable.
class ExportPreviewWidget extends StatelessWidget {
  const ExportPreviewWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 320),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
      ),
      // Code reads left to right: start the sideways scroll at its left.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              text,
              textDirection: TextDirection.ltr,
              style: context.textStyles.body.copyWith(
                fontFamily: 'monospace',
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
