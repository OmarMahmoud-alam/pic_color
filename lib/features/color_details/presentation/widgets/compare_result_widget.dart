import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// Two squares side by side, ΔE and the verdict (F19).
class CompareResultWidget extends StatelessWidget {
  const CompareResultWidget({
    super.key,
    required this.first,
    required this.second,
    required this.delta,
    required this.verdict,
  });

  final ArgbColor first;
  final ArgbColor second;
  final String delta;
  final String verdict;

  @override
  Widget build(BuildContext context) {
    Widget square(ArgbColor color, BorderRadiusDirectional radius) => Expanded(
      child: Container(
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color(color.value),
          borderRadius: radius,
        ),
        child: Text(
          ColorFormatter.hex(color),
          textDirection: TextDirection.ltr,
          style: context.textStyles.label.copyWith(
            color: Color(Contrast.bestTextOn(color).value),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            square(
              first,
              const BorderRadiusDirectional.horizontal(
                start: Radius.circular(14),
              ),
            ),
            square(
              second,
              const BorderRadiusDirectional.horizontal(
                end: Radius.circular(14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text(verdict, style: context.textStyles.title)),
            Text(
              delta,
              textDirection: TextDirection.ltr,
              style: context.textStyles.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
