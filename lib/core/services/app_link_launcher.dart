import 'package:pic_color/translate/translate.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pic_color/core/services/app_toast.dart';

/// Opens a link in whatever app owns it — the dialer for `tel:`, the mail
/// client for `mailto:`, the browser (or WhatsApp) for `https:`.
///
/// Centralized so every caller gets the same failure behaviour: a device
/// with no mail client, or a WhatsApp link on a phone without it, reports
/// itself instead of leaving a tap that silently does nothing.
class AppLinkLauncher {
  const AppLinkLauncher._();

  static Future<void> open(BuildContext context, Uri uri) async {
    bool opened;
    try {
      // `externalApplication` rather than the default: these links belong to
      // other apps, not to an in-app web view.
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }

    if (opened || !context.mounted) return;
    AppToast.failure(context, context.tr.commonLinkFailed);
  }
}
