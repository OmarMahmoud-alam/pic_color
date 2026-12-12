import 'package:flutter/material.dart';

import 'package:pic_color/core/common/widgets/decorative_header_backdrop.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/app_assets.dart';

/// Branded purple header over a rounded white sheet (Login, Verify OTP).
class HeaderSheetScaffold extends StatelessWidget {
  const HeaderSheetScaffold({
    super.key,
    required this.header,
    required this.body,
  });

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.primary,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Stack(
            children: [
              const Positioned.fill(
                child: DecorativeHeaderBackdrop(
                  backdropAsset: AppAssets.authHeaderBackdrop,
                  glowAsset: AppAssets.authHeaderGlow,
                  watermarkAsset: AppAssets.authHeaderLogoMark,
                ),
              ),
              header,
            ],
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}
