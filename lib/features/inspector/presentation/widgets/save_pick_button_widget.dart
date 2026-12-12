import 'package:flutter/material.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Saves the picked color to the library; a filled bookmark once saved.
class SavePickButtonWidget extends StatelessWidget {
  const SavePickButtonWidget({
    super.key,
    required this.status,
    required this.onPressed,
  });

  final RequestStatus status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final saved = status.isSuccess;
    final tone = switch (status) {
      RequestStatus.success => context.colors.success,
      RequestStatus.failure => context.colors.error,
      _ => context.colors.textPrimary,
    };
    return Tooltip(
      message: saved ? context.tr.pickerSaved : context.tr.pickerSave,
      child: Material(
        color: context.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: status.isLoading ? null : onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: status.isLoading
                ? const Padding(
                    padding: EdgeInsetsDirectional.all(14),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_add_outlined,
                    color: tone,
                  ),
          ),
        ),
      ),
    );
  }
}
