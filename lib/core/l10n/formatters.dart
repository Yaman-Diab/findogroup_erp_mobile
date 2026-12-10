import 'package:intl/intl.dart';

/// Number / date formatting that matches the web client
/// (DESIGN_SYSTEM.md §5.5): **Latin digits in Arabic too**, Gregorian dates.
///
/// Call `initializeDateFormatting()` once at start-up (done in `main` and in
/// tests).
abstract final class AppFormatters {
  static String _intlLocale(String lang) => lang == 'ar' ? 'ar' : 'en_GB';

  /// "23 Nov 2026" / "23 نوفمبر 2026".
  static String date(DateTime d, String lang) => _format('d MMM y', d, lang);

  /// "Monday 23 Nov" / "الاثنين 23 نوفمبر".
  static String weekdayDate(DateTime d, String lang) =>
      _format('EEEE d MMMM', d, lang);

  // Flutter's localizations replace intl's `ar` symbols with ones that default
  // to Arabic-Indic digits, so Latin digits are requested explicitly.
  static String _format(String pattern, DateTime d, String lang) =>
      (DateFormat(pattern, _intlLocale(lang))..useNativeDigits = false)
          .format(d);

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
