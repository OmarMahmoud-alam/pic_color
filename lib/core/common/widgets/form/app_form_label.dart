import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Label rendered above a field, with an optional required marker. Shared by
/// every `App*Field` so labels line up across a form.
class AppFormLabel extends StatelessWidget {
  const AppFormLabel(this.text, {super.key, this.isRequired = false});

  final String text;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8, start: 2),
      child: Text.rich(
        TextSpan(
          text: text,
          style: context.textStyles.label.copyWith(
            color: context.colors.textPrimary,
          ),
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(color: context.colors.error),
              ),
          ],
        ),
      ),
    );
  }
}

/// Wraps a field with its [AppFormLabel] when a label is given.
class AppLabeledField extends StatelessWidget {
  const AppLabeledField({
    super.key,
    required this.child,
    this.label,
    this.isRequired = false,
  });

  final String? label;
  final bool isRequired;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (label == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFormLabel(label!, isRequired: isRequired),
        child,
      ],
    );
  }
}
