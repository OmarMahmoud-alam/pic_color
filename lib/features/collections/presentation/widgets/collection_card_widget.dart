import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/common/widgets/palette_strip_widget.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';

enum CollectionMenu { rename, delete }

/// A collection in the list: name, count, its newest colors, a menu and
/// the drag handle.
class CollectionCardWidget extends StatelessWidget {
  const CollectionCardWidget({
    super.key,
    required this.collection,
    required this.countLabel,
    required this.renameLabel,
    required this.deleteLabel,
    required this.index,
    required this.onTap,
    required this.onMenu,
  });

  final ColorCollection collection;
  final String countLabel;
  final String renameLabel;
  final String deleteLabel;
  final int index;
  final VoidCallback onTap;
  final ValueChanged<CollectionMenu> onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 10),
      child: Material(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        color: context.colors.textHint,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.name,
                            style: context.textStyles.title,
                          ),
                          Text(countLabel, style: context.textStyles.hint),
                        ],
                      ),
                    ),
                    PopupMenuButton<CollectionMenu>(
                      onSelected: onMenu,
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: CollectionMenu.rename,
                          child: Text(renameLabel),
                        ),
                        PopupMenuItem(
                          value: CollectionMenu.delete,
                          child: Text(
                            deleteLabel,
                            style: TextStyle(color: context.colors.error),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (collection.preview.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: PaletteStripWidget(
                      height: 32,
                      swatches: [
                        for (final color in collection.preview)
                          PaletteSwatch(color: color, share: 1),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
