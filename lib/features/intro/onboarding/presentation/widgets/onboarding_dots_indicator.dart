import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

class OnboardingDotsIndicator extends StatelessWidget {
  final int current;
  final int total;

  const OnboardingDotsIndicator({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        final isActive = index == current;
        return Padding(
          padding: EdgeInsetsDirectional.only(end: index == total - 1 ? 0 : 5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: isActive ? 40 : 4,
            height: 4,
            decoration: BoxDecoration(
              color: isActive
                  ? context.colors.onPrimary
                  : context.colors.onPrimary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
