import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'app_form_label.dart';
import 'app_input_decoration.dart';

/// Read-only, tap-to-pick field shell shared by the date, location, dropdown
/// and file fields. Draws the standard input box with [display] text (or the
/// hint), an optional leading icon, a trailing widget, and the validation
/// error below — the concrete field supplies [onTap] and the value.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.onTap,
    this.display,
    this.hint,
    this.label,
    this.isRequired = false,
    this.enabled = true,
    this.errorText,
    this.prefixIcon,
    this.trailing,
    this.child,
  });

  final VoidCallback? onTap;

  /// Text shown when a value is selected.
  final String? display;
  final String? hint;
  final String? label;
  final bool isRequired;
  final bool enabled;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? trailing;

  /// Replaces the text area entirely (e.g. an image preview).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final hasValue = display != null && display!.isNotEmpty;
    return AppLabeledField(
      label: label,
      isRequired: isRequired,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppInputDecoration.radius),
        child: InputDecorator(
          isEmpty: !hasValue && child == null,
          decoration: AppInputDecoration.build(
            context,
            hint: hint,
            enabled: enabled,
            errorText: errorText,
            prefixIcon: prefixIcon,
            suffixIcon:
                trailing ??
                const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
          ),
          child:
              child ??
              Text(
                hasValue ? display! : (hint ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: hasValue
                    ? context.textStyles.body.copyWith(
                        color: enabled
                            ? context.colors.textPrimary
                            : context.colors.textHint,
                      )
                    : context.textStyles.hint,
              ),
        ),
      ),
    );
  }
}
