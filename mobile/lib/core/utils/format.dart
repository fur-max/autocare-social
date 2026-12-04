import 'package:intl/intl.dart';

import '../localization/l10n.dart';

String formatKm(num value, String lang) => NumberFormat.decimalPattern(lang == 'en' ? 'en_US' : 'tr_TR').format(value);
String formatMoney(num value, String lang, {String currency = 'TRY'}) =>
    NumberFormat.currency(locale: lang == 'en' ? 'en_US' : 'tr_TR', symbol: currency == 'TRY' ? '₺' : currency, decimalDigits: value % 1 == 0 ? 0 : 2).format(value);
String formatDate(DateTime d, String lang) => DateFormat.yMMMd(lang).format(d);
String formatDateShort(DateTime d, String lang) => DateFormat.MMMd(lang).format(d);
String formatMonth(DateTime d, String lang) => DateFormat.MMM(lang).format(d);
String formatMonthYear(DateTime d, String lang) => DateFormat.yMMMM(lang).format(d);

String relativeTime(AppLocalizations l, DateTime t, String lang) {
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return l.timeJustNow;
  if (diff.inMinutes < 60) return l.timeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l.timeHoursAgo(diff.inHours);
  if (diff.inDays < 7) return l.timeDaysAgo(diff.inDays);
  return formatDate(t, lang);
}

/// Parses user-entered numbers like "28.500" or "28 500".
int? parseIntLoose(String s) => int.tryParse(s.replaceAll(RegExp(r'[\s.,]'), ''));
double? parseDecimal(String s) {
  final cleaned = s.trim().replaceAll(' ', '');
  if (cleaned.isEmpty) return null;
  // Accept both "1.250,50" (tr) and "1250.50" (en).
  final normalized = cleaned.contains(',') ? cleaned.replaceAll('.', '').replaceAll(',', '.') : cleaned;
  return double.tryParse(normalized);
}
