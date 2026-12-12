import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/core/utils/app_assets.dart';

/// The trailing chevron on a row that opens another screen — Settings rows,
/// the profile card, the Contact Us channels.
///
/// The source asset already points in the RTL "forward" direction, so it
/// only needs a flip under LTR (see rules §12/§17 — never ship a pre-flipped
/// asset). Shared rather than repeated per feature so no row can end up with
/// a chevron pointing back the way the reader came from.
class AppDisclosureChevron extends StatelessWidget {
  final Color? color;

  const AppDisclosureChevron({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      AppAssets.icSettingsChevron,
      width: 16,
      height: 16,
      colorFilter: ColorFilter.mode(
        color ?? context.colors.textPlaceholder,
        BlendMode.srcIn,
      ),
    );

    return Directionality.of(context) == TextDirection.ltr
        ? Transform.flip(flipX: true, child: icon)
        : icon;
  }
}
