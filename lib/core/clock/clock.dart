abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

final class FixedClock implements Clock {
  const FixedClock(this.instant);

  factory FixedClock.mock() => FixedClock(DateTime(2026, 12, 8, 9));

  final DateTime instant;

  @override
  DateTime now() => instant;
}
