import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/color_row_widget.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/date_time_x.dart';
import 'package:pic_color/translate/translate.dart';

/// One picked color in the history, with a one-tap save (F09).
class HistoryItemWidget extends StatelessWidget {
  const HistoryItemWidget({
    super.key,
    required this.entry,
    required this.saved,
    required this.onSave,
  });

  final HistoryEntry entry;
  final bool saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return ColorRowWidget(
      color: entry.color,
      title: ColorFormatter.format(entry.color, ColorFormat.hex),
      subtitle: entry.createdAt.relativeLabel(context),
      trailing: IconButton(
        tooltip: saved
            ? context.tr.librarySavedFromHistory
            : context.tr.librarySaveFromHistory,
        onPressed: saved ? null : onSave,
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
          color: saved ? context.colors.success : context.colors.textPrimary,
        ),
      ),
    );
  }
}
