import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// "Latest colors" before any color is picked (phase 2 fills it).
class RecentColorsEmptyWidget extends StatelessWidget {
  const RecentColorsEmptyWidget({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textStyles.sectionTitle),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 20,
            vertical: 32,
          ),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(
                Icons.palette_outlined,
                size: 32,
                color: context.colors.textHint,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textStyles.hint,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
