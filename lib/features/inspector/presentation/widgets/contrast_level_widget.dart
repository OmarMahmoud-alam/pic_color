import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// "AA normal text  ≥ 4.5  Pass".
class ContrastLevelWidget extends StatelessWidget {
  const ContrastLevelWidget({super.key, required this.level});

  final ContrastLevel level;

  @override
  Widget build(BuildContext context) {
    final tone = level.passes ? context.colors.success : context.colors.error;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              level.labelKey.tr(context),
              style: context.textStyles.body.copyWith(fontSize: 13),
            ),
          ),
          Text(
            '≥ ${level.minimum}',
            textDirection: TextDirection.ltr,
            style: context.textStyles.hint.copyWith(fontSize: 12),
          ),
          const SizedBox(width: 10),
          Container(
            width: 52,
            alignment: Alignment.center,
            padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              level.resultKey.tr(context),
              style: context.textStyles.label.copyWith(
                color: tone,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
