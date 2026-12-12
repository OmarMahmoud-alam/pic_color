import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// "آخر الألوان" with "عرض الكل" when there is something to show.
class RecentColorsHeaderWidget extends StatelessWidget {
  const RecentColorsHeaderWidget({super.key, this.onViewAll});

  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr.homeRecentTitle,
            style: context.textStyles.sectionTitle,
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: Text(context.tr.homeViewAll, style: context.textStyles.hint),
          ),
      ],
    );
  }
}
