import 'package:findo_erp/core/l10n/weekday_letter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the week starts on the Saturday on or before the date', () {
    expect(weekStartSaturday(DateTime(2026, 12, 5)), DateTime(2026, 12, 5));
    expect(weekStartSaturday(DateTime(2026, 12, 9, 15)), DateTime(2026, 12, 5));
    expect(weekStartSaturday(DateTime(2026, 12, 11)), DateTime(2026, 12, 5));
    expect(weekStartSaturday(DateTime(2027, 1, 1)), DateTime(2026, 12, 26));
  });

  test('one letter key per weekday', () {
    expect(weekdayLetterKey(DateTime(2026, 12, 5)), 'weekday_letter.sat');
    expect(weekdayLetterKey(DateTime(2026, 12, 11)), 'weekday_letter.fri');
  });
}
