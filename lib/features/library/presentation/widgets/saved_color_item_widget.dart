import 'package:flutter/material.dart';

import 'package:pic_color/core/common/source_name_x.dart';
import 'package:pic_color/core/common/widgets/color_row_widget.dart';
import 'package:pic_color/core/common/widgets/favorite_star_widget.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/utils/date_time_x.dart';
import 'package:pic_color/features/library/presentation/widgets/library_group_header_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// One saved color in the library, with its group heading when it starts
/// one. The note, when there is one, replaces the time.
class SavedColorItemWidget extends StatelessWidget {
  const SavedColorItemWidget({
    super.key,
    required this.color,
    required this.value,
    required this.startsGroup,
    required this.groupByApp,
    required this.onTap,
    required this.onFavorite,
  });

  final SavedColor color;
  final String value;

  /// True when the row starts a group, so its heading goes above it.
  final bool startsGroup;
  final bool groupByApp;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final app = context.sourceName(
      package: color.sourcePackage,
      label: color.sourceLabel,
    );
    final detail = color.note.isNotEmpty
        ? color.note
        : color.createdAt.relativeLabel(context);
    final row = ColorRowWidget(
      color: color.color,
      title: value,
      subtitle: '$app${context.tr.commonListSeparator}$detail',
      onTap: onTap,
      trailing: FavoriteStarWidget(
        isFavorite: color.isFavorite,
        tooltip: color.isFavorite
            ? context.tr.libraryUnfavorite
            : context.tr.libraryFavorite,
        onPressed: onFavorite,
      ),
    );
    if (!startsGroup) return row;
    final label = groupByApp ? app : color.createdAt.dateLabel(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LibraryGroupHeaderWidget(label: label),
        row,
      ],
    );
  }
}
