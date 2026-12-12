import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// The detected gradient as a bar, its stops, and the copy buttons.
class GradientResultWidget extends StatelessWidget {
  const GradientResultWidget({
    super.key,
    required this.gradient,
    required this.flutterLabel,
    required this.cssLabel,
    required this.onCopyFlutter,
    required this.onCopyCss,
    this.copiedLabel,
  });

  final DetectedGradient gradient;
  final String flutterLabel;
  final String cssLabel;
  final VoidCallback onCopyFlutter;
  final VoidCallback onCopyCss;

  /// Shown under the buttons once the code is copied.
  final String? copiedLabel;

  @override
  Widget build(BuildContext context) {
    final stops = gradient.stops;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The gradient runs left to right, as on screen.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 28,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [for (final s in stops) Color(s.color.value)],
                    stops: [for (final s in stops) s.position],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                children: [
                  for (final s in stops)
                    Text(
                      '${ColorFormatter.hex(s.color)} '
                      '${(s.position * 100).round()}%',
                      style: context.textStyles.hint,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: onCopyFlutter,
                child: Text(flutterLabel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: onCopyCss,
                child: Text(cssLabel),
              ),
            ),
          ],
        ),
        if (copiedLabel case final label?) ...[
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.textStyles.hint.copyWith(
              color: context.colors.success,
            ),
          ),
        ],
      ],
    );
  }
}
