import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

enum ColorAction {
  details,
  collections,
  copy,
  share,
  note,
  delete,
  export,
  pin,
  compare,
}

/// The actions of one saved color; pops with the chosen [ColorAction].
class ColorActionsSheetWidget extends StatelessWidget {
  const ColorActionsSheetWidget({super.key, required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    Widget item(
      ColorAction action,
      IconData icon,
      String label, {
      Color? tone,
    }) => ListTile(
      leading: Icon(icon, color: tone ?? context.colors.textPrimary),
      title: Text(label, style: context.textStyles.body.copyWith(color: tone)),
      onTap: () => Navigator.of(context).pop(action),
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Text(
              value,
              textDirection: TextDirection.ltr,
              style: context.textStyles.title,
            ),
          ),
          item(
            ColorAction.details,
            Icons.info_outline_rounded,
            context.tr.detailsOpen,
          ),
          item(
            ColorAction.collections,
            Icons.create_new_folder_outlined,
            context.tr.collectionsAddTo,
          ),
          item(ColorAction.copy, Icons.copy_rounded, context.tr.libraryCopy),
          item(ColorAction.share, Icons.share_rounded, context.tr.libraryShare),
          item(
            ColorAction.note,
            Icons.edit_note_rounded,
            context.tr.libraryEditNote,
          ),
          item(
            ColorAction.delete,
            Icons.delete_outline_rounded,
            context.tr.libraryDelete,
            tone: context.colors.error,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
