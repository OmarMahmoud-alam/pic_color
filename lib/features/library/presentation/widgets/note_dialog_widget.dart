import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Edits a color's note; pops with the new text, or null on cancel.
class NoteDialogWidget extends StatefulWidget {
  const NoteDialogWidget({super.key, required this.initial});

  final String initial;

  @override
  State<NoteDialogWidget> createState() => _NoteDialogWidgetState();
}

class _NoteDialogWidgetState extends State<NoteDialogWidget> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.colors.surface,
      title: Text(context.tr.libraryEditNote, style: context.textStyles.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 120,
        style: context.textStyles.body,
        decoration: InputDecoration(hintText: context.tr.libraryNoteHint),
        onSubmitted: (text) => Navigator.of(context).pop(text),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr.libraryCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(context.tr.librarySaveNote),
        ),
      ],
    );
  }
}
