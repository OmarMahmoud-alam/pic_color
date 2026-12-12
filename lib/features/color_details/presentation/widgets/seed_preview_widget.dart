import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';

/// A tiny screen painted with the seed scheme's roles (F20).
class SeedPreviewWidget extends StatelessWidget {
  const SeedPreviewWidget({super.key, required this.roles});

  final Map<String, ArgbColor> roles;

  Color _role(String name) => Color((roles[name] ?? const ArgbColor(0)).value);

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.label;
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: _role('surface'),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _role('outlineVariant')),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: _role('primaryContainer'),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'primaryContainer',
              textDirection: TextDirection.ltr,
              style: style.copyWith(color: _role('onPrimaryContainer')),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _role('primary'),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'primary',
                    style: style.copyWith(color: _role('onPrimary')),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 40,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _role('secondaryContainer'),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'secondary',
                  style: style.copyWith(color: _role('onSecondaryContainer')),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 20,
                backgroundColor: _role('tertiary'),
                child: Icon(Icons.star_rounded, color: _role('onTertiary')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'onSurface · onSurfaceVariant',
            textDirection: TextDirection.ltr,
            style: style.copyWith(color: _role('onSurface')),
          ),
        ],
      ),
    );
  }
}
