import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Search plus the app/date grouping switch.
class LibrarySearchBarWidget extends StatelessWidget {
  const LibrarySearchBarWidget({
    super.key,
    required this.onChanged,
    required this.groupByApp,
    required this.onToggleGrouping,
  });

  final ValueChanged<String> onChanged;
  final bool groupByApp;
  final VoidCallback onToggleGrouping;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: context.textStyles.body,
              decoration: InputDecoration(
                hintText: context.tr.librarySearchHint,
                hintStyle: context.textStyles.hint,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.colors.textHint,
                ),
                filled: true,
                fillColor: context.colors.surface,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: groupByApp
                ? context.tr.libraryGroupByApp
                : context.tr.libraryGroupByDate,
            onPressed: onToggleGrouping,
            icon: Icon(
              groupByApp ? Icons.apps_rounded : Icons.calendar_today_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
