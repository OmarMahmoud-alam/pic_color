import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The app name or the day above a group of colors.
class LibraryGroupHeaderWidget extends StatelessWidget {
  const LibraryGroupHeaderWidget({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8, bottom: 8, start: 4),
      child: Text(label, style: context.textStyles.sectionTitle),
    );
  }
}
