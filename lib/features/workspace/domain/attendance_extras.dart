import 'package:equatable/equatable.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';

// FAKE (user decision 2026-12-11): the values in this file have NO source in
// the current API. They exist so the screens can match the prototype now.
// When the API is wired they must come from a backend change (to be listed in
// docs/flutter-migration/MOBILE_API_REQUIREMENTS.md) or be removed.

/// Shift details the prototype shows but `GET /attendance/today` does not send.
final class ShiftExtras extends Equatable {
  const ShiftExtras({this.shiftEnd});

  /// FAKE — missing item 2: end of the shift. (Item 1, the opening time, is
  /// real: `opens` in `GET /attendance/today`.)
  final ClockTime? shiftEnd;

  @override
  List<Object?> get props => [shiftEnd];
}

/// One day of the "attendance this week" chart.
final class AttendanceDay extends Equatable {
  const AttendanceDay({required this.date, required this.ratio, this.record});

  final DateTime date;

  /// REAL: the day's row from `recent` of `GET /attendance/today` (today: its
  /// `record`), or `null` when the server sent none for that day.
  final AttendanceDaySummary? record;

  /// FAKE — missing item 3: 0…1 share of the day attended.
  final double ratio;

  @override
  List<Object?> get props => [date, record, ratio];
}

/// The working week holding today, always Saturday → Friday (seven days).
/// Days after today are in the list with no record and a zero ratio.
final class AttendanceWeek extends Equatable {
  const AttendanceWeek({
    required this.days,
    required this.percent,
    required this.todayIndex,
  });

  final List<AttendanceDay> days;

  /// FAKE — missing item 3: the week's attendance percentage.
  final int percent;

  /// Position of today in [days] (0 = Saturday … 6 = Friday).
  final int todayIndex;

  @override
  List<Object?> get props => [days, percent, todayIndex];
}
