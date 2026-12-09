import 'package:findo_erp/core/clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mock clock always returns the same December 8, 2026 instant', () {
    final clock = FixedClock.mock();
    expect(clock.now(), DateTime(2026, 12, 8, 9));
    expect(clock.now(), same(clock.now()));
  });
}
