import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:pic_color/translate/translate.dart';

/// Locale-aware display formatting for order timestamps. The real API
/// returns raw ISO datetimes (no pre-formatted display strings like the old
/// stub assumed) — formatting now happens client-side, once, here.
extension DateTimeX on DateTime {
  String timeLabel(BuildContext context) =>
      DateFormat.jm(Localizations.localeOf(context).languageCode).format(this);

  /// The full date — "September 4, 2026", "٤ سبتمبر ٢٠٢٦". For rows that own
  /// a line of their own (reservation details, the completed summary).
  String dateLabel(BuildContext context) => DateFormat.yMMMMd(
    Localizations.localeOf(context).languageCode,
  ).format(this);

  /// The same date with the month abbreviated — "Sep 4, 2026". For the card
  /// row that puts the date, a separator, and the time on one line beside a
  /// service name: the English full form is roughly twice the width of the
  /// Arabic one and does not fit there, which is what overflowed that row.
  String compactDateLabel(BuildContext context) => DateFormat.yMMMd(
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
