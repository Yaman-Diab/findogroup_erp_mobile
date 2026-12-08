import 'package:intl/intl.dart';

/// Number / date formatting that matches the web client
/// (DESIGN_SYSTEM.md §5.5): **Latin digits in Arabic too**, Gregorian dates.
///
/// Call `initializeDateFormatting()` once at start-up (done in `main` and in
/// tests). Intl's plain `ar` locale uses Latin digits; `ar_EG` would produce
/// Arabic-Indic digits and must not be used.
abstract final class AppFormatters {
  static String _intlLocale(String lang) => lang == 'ar' ? 'ar' : 'en_GB';

  /// "23 Nov 2026" / "23 نوفمبر 2026".
  static String date(DateTime d, String lang) =>
      DateFormat('d MMM y', _intlLocale(lang)).format(d);

  /// "Monday 23 Nov" / "الاثنين 23 نوفمبر".
  static String weekdayDate(DateTime d, String lang) =>
      DateFormat('EEEE d MMMM', _intlLocale(lang)).format(d);

  /// Whole numbers and counts (no grouping surprises, Latin digits).
  static String number(num n) => NumberFormat.decimalPattern('en').format(n);

  /// "14:30" from a wire `datetime` (`YYYY-MM-DDTHH:MM`, no offset) — shown
  /// as written, with Latin digits.
  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// Money = number + currency label after a space: `ج.م.` / `EGP`.
  static String money(num amount, String lang, {String currency = 'EGP'}) {
    final label = currency == 'EGP' && lang == 'ar' ? 'ج.م.' : currency;
    final hasFraction = amount % 1 != 0;
    final value = NumberFormat(hasFraction ? '#,##0.00' : '#,##0', 'en')
        .format(amount);
    return '$value $label';
  }
}
