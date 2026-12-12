import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Checkbox with a tappable label (terms, opt-ins). As a `FormField<bool>`,
/// [isRequired] makes `Form.validate()` fail while unchecked.
class AppCheckboxField extends FormField<bool> {
  AppCheckboxField({
    super.key,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Widget label,
    bool isRequired = false,
    super.enabled = true,
    super.autovalidateMode,
  }) : super(
         initialValue: value,
         validator: (checked) =>
             isRequired && checked != true ? _requiredMessage : null,
         builder: (state) {
           final context = state.context;
           final checked = state.value ?? false;
           void toggle() {
             if (!enabled) return;
             state.didChange(!checked);
             onChanged(!checked);
           }

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             mainAxisSize: MainAxisSize.min,
             children: [
               InkWell(
                 onTap: toggle,
                 borderRadius: BorderRadius.circular(8),
                 child: Row(
                   children: [
                     Checkbox(
                       value: checked,
                       onChanged: enabled ? (_) => toggle() : null,
                       activeColor: context.colors.primary,
                     ),
                     Expanded(
                       child: DefaultTextStyle(
                         style: context.textStyles.body.copyWith(fontSize: 14),
                         child: label,
                       ),
                     ),
                   ],
                 ),
               ),
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsetsDirectional.only(start: 12),
                   child: Text(
                     state.errorText == _requiredMessage
                         ? context.tr.formRequired
                         : state.errorText!,
                     style: context.textStyles.hint.copyWith(
                       color: context.colors.error,
                     ),
                   ),
                 ),
             ],
           );
         },
       );

  static const String _requiredMessage = '__required__';
}
