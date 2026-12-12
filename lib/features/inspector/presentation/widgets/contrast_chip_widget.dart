import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/picker_cubit.dart';

/// "White 2.8 ×" / "Black AAA 7.4" (FigCraft O2).
class ContrastChipWidget extends StatelessWidget {
  const ContrastChipWidget({
    super.key,
    required this.label,
    required this.ratio,
    required this.grade,
  });

  final String label;
  final double ratio;
  final ContrastGrade grade;

  @override
  Widget build(BuildContext context) {
    final passes = grade != ContrastGrade.fail;
    final tone = passes ? context.colors.success : context.colors.error;
    final mark = switch (grade) {
      ContrastGrade.aaa => 'AAA',
      ContrastGrade.aa => 'AA',
      ContrastGrade.fail => '×',
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        // Truncated, not rounded: 4.47 must not read as a passing 4.5.
        '$label ${((ratio * 10).floor() / 10).toStringAsFixed(1)} $mark',
        style: context.textStyles.label.copyWith(color: tone, fontSize: 12),
      ),
    );
  }
}
