import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The color itself, big, with its name and code on it.
class DetailsHeroWidget extends StatelessWidget {
  const DetailsHeroWidget({
    super.key,
    required this.color,
    required this.title,
    required this.code,
    required this.onCopy,
  });

  final ArgbColor color;
  final String title;
  final String code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final ink = Color(Contrast.bestTextOn(color).value);
    return Material(
      color: Color(color.value),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onCopy,
        child: SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: context.textStyles.title.copyWith(color: ink),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      code,
                      textDirection: TextDirection.ltr,
                      style: context.textStyles.h1.copyWith(color: ink),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.copy_rounded, size: 20, color: ink),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
