import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pic_color/translate/translate.dart';
import 'app_text_field.dart';

/// Search box with debounce and a clear button. [onSearch] fires once the
/// user pauses for [debounce] (and immediately on submit / clear).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.onSearch,
    this.controller,
    this.hint,
    this.debounce = const Duration(milliseconds: 400),
    this.autofocus = false,
  });

  final ValueChanged<String> onSearch;
  final TextEditingController? controller;
  final String? hint;
  final Duration debounce;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onSearch(value.trim()));
    setState(() {}); // toggles the clear button
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    widget.onSearch('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      hint: widget.hint ?? context.tr.formSearch,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      prefixIcon: const Icon(Icons.search, size: 22),
      suffix: _controller.text.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: _clear,
            ),
      onChanged: _onChanged,
      onSubmitted: (value) {
        _timer?.cancel();
        widget.onSearch(value.trim());
      },
    );
  }
}
