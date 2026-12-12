import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// The line under the Start button; a failed start shows in the warning tone.
class PermissionsHintWidget extends StatelessWidget {
  const PermissionsHintWidget({
    super.key,
    required this.text,
    required this.isError,
  });

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.textStyles.hint.copyWith(
          color: isError ? context.colors.warning : null,
        ),
      ),
    );
  }
}
