import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:pic_color/translate/translate.dart';
import 'app_picker_field.dart';

/// Date picker field. Tapping opens the Material date picker in the app's
/// locale; the value is displayed with [format] (defaults to the locale's
/// `yMMMd`, so Arabic shows Arabic month names and numerals).
///
/// Works as a `FormField<DateTime>`: pass [validator] and/or [isRequired] and
/// it participates in `Form.validate()`.
class AppDateField extends FormField<DateTime> {
  AppDateField({
    super.key,
    DateTime? value,
    required ValueChanged<DateTime?> onChanged,
    String? label,
    String? hint,
    bool isRequired = false,
    super.enabled = true,
    DateTime? firstDate,
    DateTime? lastDate,
    DateFormat? format,
    Widget? prefixIcon = const Icon(Icons.calendar_today_outlined, size: 20),
    FormFieldValidator<DateTime>? validator,
    super.autovalidateMode,
  }) : super(
         initialValue: value,
         validator: (date) {
           if (isRequired && date == null) return _requiredMessage;
           return validator?.call(date);
         },
         builder: (state) {
           final context = state.context;
           final locale = context.locale.toString();
           final formatter = format ?? DateFormat.yMMMd(locale);

           Future<void> pick() async {
             final now = DateTime.now();
             final picked = await showDatePicker(
               context: context,
               initialDate: state.value ?? now,
               firstDate: firstDate ?? DateTime(now.year - 100),
               lastDate: lastDate ?? DateTime(now.year + 10),
               locale: context.locale,
             );
             if (picked == null) return;
             state.didChange(picked);
             onChanged(picked);
           }

           return AppPickerField(
             onTap: pick,
             label: label,
             isRequired: isRequired,
             enabled: enabled,
             hint: hint ?? context.tr.formSelectDate,
             display: state.value == null
                 ? null
                 : formatter.format(state.value!),
             errorText: state.errorText == _requiredMessage
                 ? context.tr.formRequired
                 : state.errorText,
             prefixIcon: prefixIcon,
             trailing: state.value != null && enabled
                 ? IconButton(
                     tooltip: context.tr.formRemove,
                     icon: const Icon(Icons.close, size: 20),
                     onPressed: () {
                       state.didChange(null);
                       onChanged(null);
                     },
                   )
                 : null,
           );
         },
       );

  /// Sentinel resolved to the localized text inside the builder, where a
  /// [BuildContext] exists. Validators run without one.
  static const String _requiredMessage = '__required__';
}
