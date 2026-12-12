import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/app_spectrum_mark.dart';
import 'package:pic_color/core/theme/theme.dart';

class PermissionsHeaderWidget extends StatelessWidget {
  const PermissionsHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSpectrumMark(size: 64),
        const SizedBox(height: 20),
        Text(title, style: context.textStyles.h1),
        const SizedBox(height: 8),
        Text(subtitle, style: context.textStyles.body),
      ],
    );
  }
}
