import 'package:easy_localization/easy_localization.dart' hide NumberFormat;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

abstract final class AppFormat {
  static final _decimal = NumberFormat('#,##0.##', 'en');
  static final _currency = NumberFormat('#,##0.00', 'en');

  static String number(num value) => _decimal.format(value);
  static String money(num value, {required String symbol}) =>
      '${_currency.format(value)} $symbol';
  static String percent(num value) => '${number(value)}%';
  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  static int daysUntil(DateTime day, DateTime today) {
    final start = DateTime.utc(today.year, today.month, today.day);
    final end = DateTime.utc(day.year, day.month, day.day);
    return end.difference(start).inDays;
  }

  static String relativeDue(
    BuildContext context,
    DateTime day,
    DateTime today,
  ) {
    final days = daysUntil(day, today);
    if (days == 0) return context.tr('common.record_due_today');
    final key = days > 0 ? 'common.record_due_future' : 'common.record_overdue';
    return context.plural(key, days.abs(), args: [number(days.abs())]);
  }
}
