import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// One color before → after; an empty slot for added or removed.
class DiffRowWidget extends StatelessWidget {
  const DiffRowWidget({
    super.key,
    required this.entry,
    required this.kindLabel,
  });

  final DiffEntry entry;
  final String kindLabel;

  @override
  Widget build(BuildContext context) {
    final before = entry.before;
    final after = entry.after;
    final deltaE = entry.kind == DiffKind.changed
        ? ' · ΔE ${entry.deltaE.toStringAsFixed(1)}'
        : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      // Before on the left, after on the right, in both directions.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            _Chip(color: before),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward_rounded, size: 18),
            ),
            _Chip(color: after),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      if (before != null) ColorFormatter.hex(before),
                      if (after != null && after != before)
                        ColorFormatter.hex(after),
                    ].join(' → '),
                    style: context.textStyles.body,
                  ),
                  Text(
                    '$kindLabel$deltaE',
                    style: context.textStyles.hint,
                    textDirection: Directionality.of(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.color});

  final ArgbColor? color;

  @override
  Widget build(BuildContext context) {
    final value = color;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: value == null ? null : Color(value.value),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.divider),
      ),
      child: value == null
          ? Icon(Icons.remove_rounded, color: context.colors.textSecondary)
          : null,
    );
  }
}
