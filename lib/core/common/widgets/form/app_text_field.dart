import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';
import 'app_form_label.dart';
import 'app_input_decoration.dart';

/// The app's standard text input. Use it for every free-text field instead
/// of a raw `TextField`/`TextFormField`.
///
/// - Optional [label] above, [hint] inside, [prefixIcon]/[suffix].
/// - [validator] runs inside a `Form`; [isRequired] adds the standard
///   "required" check in front of it.
/// - [AppTextField.password] adds the show/hide toggle.
/// - [AppTextField.multiline] grows between [minLines] and [maxLines].
///
/// Pure UI: state flows through [controller]/[onChanged]; no cubit access.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
    this.autovalidateMode,
  }) : obscureText = false;

  /// Password input with a visibility toggle.
  const AppTextField.password({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.prefixIcon,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.isRequired = false,
    this.enabled = true,
    this.autofocus = false,
    this.autovalidateMode,
  }) : obscureText = true,
       suffix = null,
       keyboardType = TextInputType.visiblePassword,
       inputFormatters = null,
       onTap = null,
       readOnly = false,
       maxLength = null,
       maxLines = 1,
       minLines = null,
       textCapitalization = TextCapitalization.none,
       textDirection = null;

  /// Multi-line input (notes, descriptions).
  const AppTextField.multiline({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.focusNode,
    this.isRequired = false,
    this.enabled = true,
    this.maxLength,
    this.minLines = 3,
    this.maxLines = 6,
    this.autovalidateMode,
  }) : obscureText = false,
       prefixIcon = null,
       suffix = null,
       keyboardType = TextInputType.multiline,
       textInputAction = TextInputAction.newline,
       inputFormatters = null,
       onSubmitted = null,
       onTap = null,
       readOnly = false,
       autofocus = false,
       textCapitalization = TextCapitalization.sentences,
       textDirection = null;

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool isRequired;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final TextCapitalization textCapitalization;

  /// Force LTR for phone numbers / codes inside an RTL layout.
  final TextDirection? textDirection;
  final AutovalidateMode? autovalidateMode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  String? _validate(String? value) {
    if (widget.isRequired && (value == null || value.trim().isEmpty)) {
      return context.tr.formRequired;
    }
    return widget.validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: widget.label,
      isRequired: widget.isRequired,
      child: TextFormField(
        controller: widget.controller,
        initialValue: widget.initialValue,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        obscureText: _obscured,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        textCapitalization: widget.textCapitalization,
        textDirection: widget.textDirection,
        maxLength: widget.maxLength,
        maxLines: widget.obscureText ? 1 : widget.maxLines,
        minLines: widget.minLines,
        style: context.textStyles.body.copyWith(
          color: widget.enabled
              ? context.colors.textPrimary
              : context.colors.textHint,
        ),
        validator: _validate,
        autovalidateMode: widget.autovalidateMode,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmitted,
        onTap: widget.onTap,
        decoration: AppInputDecoration.build(
          context,
          hint: widget.hint,
          enabled: widget.enabled,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.obscureText ? _visibilityToggle() : widget.suffix,
        ),
      ),
    );
  }

  Widget _visibilityToggle() {
    return IconButton(
      tooltip: _obscured
          ? context.tr.formShowPassword
          : context.tr.formHidePassword,
      icon: Icon(_obscured ? Icons.visibility_off : Icons.visibility),
      onPressed: () => setState(() => _obscured = !_obscured),
    );
  }
}
