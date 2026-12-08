import 'package:findogroup_erp_mobile/core/l10n/formatters.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final arabicIndic = RegExp('[٠-٩]');

  test('Arabic dates use Latin digits', () {
    final text = AppFormatters.date(DateTime(2026, 12, 8), 'ar');
    expect(text, contains('2026'));
    expect(arabicIndic.hasMatch(text), isFalse, reason: text);
  });

  test('Arabic dates stay Latin after Flutter loads its localizations',
      () async {
    // Flutter's own `ar` date symbols default to Arabic-Indic digits, and the
    // running app loads them.
    await GlobalMaterialLocalizations.delegate.load(const Locale('ar'));
    final day = DateTime(2026, 12, 8);
    // intl keeps the last locale's symbols cached; switch away so `ar` is
    // looked up again, as on a fresh start.
    AppFormatters.date(day, 'en');
    for (final text in [
      AppFormatters.date(day, 'ar'),
      AppFormatters.weekdayDate(day, 'ar'),
    ]) {
      expect(arabicIndic.hasMatch(text), isFalse, reason: text);
    }
  });

  test('English dates', () {
    expect(AppFormatters.date(DateTime(2026, 12, 8), 'en'), '8 Dec 2026');
  });

  test('time is zero-padded 24h', () {
    expect(AppFormatters.time(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });

  test('money: Arabic label for EGP, grouping, optional decimals', () {
    expect(AppFormatters.money(1500, 'ar'), '1,500 ج.م.');
    expect(AppFormatters.money(1500.5, 'en'), '1,500.50 EGP');
    expect(AppFormatters.money(10, 'en', currency: 'USD'), '10 USD');
  });

  test('numbers use Latin digits', () {
    expect(AppFormatters.number(1234567), '1,234,567');
  });
}
