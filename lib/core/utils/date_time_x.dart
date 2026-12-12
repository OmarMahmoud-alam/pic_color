import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:pic_color/translate/translate.dart';

/// Locale-aware labels for saved-at timestamps.
extension DateTimeX on DateTime {
  /// The full date — "September 4, 2026", "٤ سبتمبر ٢٠٢٦".
  String dateLabel(BuildContext context) => DateFormat.yMMMMd(
    Localizations.localeOf(context).languageCode,
  ).format(this);

  /// Coarse "how long ago" label — "الآن", "منذ 5 دقيقة", "الأمس", ...
  String relativeLabel(BuildContext context) {
    final elapsed = DateTime.now().difference(this);
    final l10n = context.tr;
    if (elapsed.inMinutes < 1) return l10n.commonTimeJustNow;
    if (elapsed.inMinutes < 60) {
      return l10n.commonTimeMinutesAgo(elapsed.inMinutes);
    }
    if (elapsed.inHours < 24) return l10n.commonTimeHoursAgo(elapsed.inHours);
    if (elapsed.inDays == 1) return l10n.commonTimeYesterday;
    return l10n.commonTimeDaysAgo(elapsed.inDays);
  }
}
