import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Pops true when the user confirms deleting [name].
class DeleteCollectionDialogWidget extends StatelessWidget {
  const DeleteCollectionDialogWidget({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr.collectionsDelete),
      content: Text(context.tr.collectionsDeleteConfirm('\u2068$name\u2069')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.tr.collectionsCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: context.colors.error),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.tr.collectionsDelete),
        ),
      ],
    );
  }
}
