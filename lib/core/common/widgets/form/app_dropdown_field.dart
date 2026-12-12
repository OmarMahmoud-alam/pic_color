import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';
import 'app_form_label.dart';
import 'app_input_decoration.dart';

/// One option of an [AppDropdownField].
class AppDropdownItem<T> {
  const AppDropdownItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final Widget? icon;
}

/// Styled single-select dropdown that matches [AppTextField]. Generic over
/// the value type; pass the options as [AppDropdownItem]s so the widget
/// never has to know how a model is displayed.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.prefixIcon,
    this.isRequired = false,
    this.enabled = true,
    this.validator,
    this.autovalidateMode,
  });

  final List<AppDropdownItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final bool isRequired;
  final bool enabled;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: label,
      isRequired: isRequired,
      child: DropdownButtonFormField<T>(
        // `initialValue` is the current API name for the selected value.
        initialValue: value,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        style: context.textStyles.body,
        dropdownColor: context.colors.surface,
        borderRadius: BorderRadius.circular(AppInputDecoration.radius),
        decoration: AppInputDecoration.build(
          context,
          hint: hint ?? context.tr.formSelect,
          enabled: enabled,
          prefixIcon: prefixIcon,
        ),
        hint: Text(
          hint ?? context.tr.formSelect,
          style: context.textStyles.hint,
        ),
        items: [
          for (final item in items)
            DropdownMenuItem<T>(
              value: item.value,
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    item.icon!,
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.body,
                    ),
                  ),
                ],
              ),
            ),
        ],
        onChanged: enabled ? onChanged : null,
        validator: (selected) {
          if (isRequired && selected == null) return context.tr.formRequired;
          return validator?.call(selected);
        },
        autovalidateMode: autovalidateMode,
      ),
    );
  }
}
