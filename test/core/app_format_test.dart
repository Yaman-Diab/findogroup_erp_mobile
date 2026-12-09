import 'package:findo_erp/core/format/app_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'EGP and numeric formats keep Latin digits with either currency label',
    () {
      expect(AppFormat.money(1234.5, symbol: 'EGP'), '1,234.50 EGP');
      expect(AppFormat.money(1234.5, symbol: 'ج.م'), '1,234.50 ج.م');
      expect(AppFormat.number(1200.75), '1,200.75');
      expect(AppFormat.percent(73.5), '73.5%');
      expect(AppFormat.date(DateTime(2026, 12, 8)), '08/12/2026');
    },
  );

  test('relative due compares calendar days across midnight', () {
    final today = DateTime(2026, 12, 8, 23, 55);
    expect(AppFormat.daysUntil(DateTime(2026, 12, 8, 1), today), 0);
    expect(AppFormat.daysUntil(DateTime(2026, 12, 9), today), 1);
    expect(AppFormat.daysUntil(DateTime(2026, 12, 6), today), -2);
  });
}
