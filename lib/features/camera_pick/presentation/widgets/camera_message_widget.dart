import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';

/// Why there is no preview, with the one thing to do about it.
class CameraMessageWidget extends StatelessWidget {
  const CameraMessageWidget({
    super.key,
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: Colors.white70,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textStyles.body.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
