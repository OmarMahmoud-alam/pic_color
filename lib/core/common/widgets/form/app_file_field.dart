import 'dart:io';

import 'package:flutter/material.dart';

import 'package:pic_color/core/locator/service_locator.dart';
import 'package:pic_color/core/services/media_picker_service.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';
import 'app_input_decoration.dart';
import 'app_picker_field.dart';

/// What an [AppFileField] picks.
enum AppFileKind {
  /// Photos via camera or gallery ([MediaPickerService]); shows a thumbnail.
  image,

  /// Any file. No file picker ships in core — pass [AppFileField.picker]
  /// (e.g. wrapping `file_picker`) or the field falls back to the image
  /// picker.
  file,
}

/// File / image upload field. Holds a local **path**; the data layer turns
/// it into an `ApiFile` for `uploadFiles`.
///
/// - Empty: shows the hint with an upload icon; tap opens the picker
///   (camera/gallery sheet for images).
/// - Filled: image → thumbnail + file name, file → name; a trailing ✕
///   clears it, tapping again replaces it.
class AppFileField extends FormField<String> {
  AppFileField({
    super.key,
    String? value,
    required ValueChanged<String?> onChanged,
    AppFileKind kind = AppFileKind.image,
    String? label,
    String? hint,
    bool isRequired = false,
    super.enabled = true,
    Future<String?> Function(BuildContext context)? picker,
    FormFieldValidator<String>? validator,
    super.autovalidateMode,
  }) : super(
         initialValue: value,
         validator: (path) {
           if (isRequired && (path == null || path.isEmpty)) {
             return _requiredMessage;
           }
           return validator?.call(path);
         },
         builder: (state) {
           final context = state.context;
           final path = state.value;
           final hasValue = path != null && path.isNotEmpty;

           Future<void> pick() async {
             final picked = await (picker ?? _pickImage)(context);
             if (picked == null) return;
             state.didChange(picked);
             onChanged(picked);
           }

           return AppPickerField(
             onTap: pick,
             label: label,
             isRequired: isRequired,
             enabled: enabled,
             hint:
                 hint ??
                 (kind == AppFileKind.image
                     ? context.tr.formChooseImage
                     : context.tr.formChooseFile),
             display: hasValue ? _fileName(path) : null,
             errorText: state.errorText == _requiredMessage
                 ? context.tr.formRequired
                 : state.errorText,
             prefixIcon: hasValue && kind == AppFileKind.image
                 ? _Thumbnail(path: path)
                 : Icon(
                     kind == AppFileKind.image
                         ? Icons.image_outlined
                         : Icons.attach_file,
                     size: 20,
                   ),
             trailing: hasValue && enabled
                 ? IconButton(
                     tooltip: context.tr.formRemove,
                     icon: const Icon(Icons.close, size: 20),
                     onPressed: () {
                       state.didChange(null);
                       onChanged(null);
                     },
                   )
                 : const Icon(Icons.upload_outlined, size: 22),
           );
         },
       );

  static const String _requiredMessage = '__required__';

  static String _fileName(String path) => path.split(RegExp(r'[\\/]')).last;

  /// Camera / gallery bottom sheet backed by the core [MediaPickerService].
  static Future<String?> _pickImage(BuildContext context) async {
    final fromCamera = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(
                sheetContext.tr.formCamera,
                style: context.textStyles.body,
              ),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                sheetContext.tr.formGallery,
                style: context.textStyles.body,
              ),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    );
    if (fromCamera == null) return null;
    return sl<MediaPickerService>().pickImage(fromCamera: fromCamera);
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppInputDecoration.radius - 2),
        child: Image.file(
          File(path),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          cacheWidth: 120,
          errorBuilder: (_, _, _) => ColoredBox(
            color: context.colors.surfaceMuted,
            child: const Icon(Icons.broken_image_outlined, size: 20),
          ),
        ),
      ),
    );
  }
}
