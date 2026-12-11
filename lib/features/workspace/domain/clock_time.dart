import 'package:equatable/equatable.dart';

/// A wall-clock time in the company time zone, as the API sends it (`HH:MM`).
final class ClockTime extends Equatable implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  factory ClockTime.ofDateTime(DateTime value) =>
      ClockTime(value.hour, value.minute);

  /// Parses `HH:MM` or `HH:MM:SS`; anything else gives `null`.
  static ClockTime? tryParse(Object? raw) {
    if (raw is! String) return null;
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(raw);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return ClockTime(hour, minute);
  }

  final int hour;
  final int minute;

  int get minutesOfDay => hour * 60 + minute;

  bool isAfter(ClockTime other) => compareTo(other) > 0;

  bool isBefore(ClockTime other) => compareTo(other) < 0;

  /// `HH:MM`, Latin digits, the wire format.
  String get hhmm =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(ClockTime other) => minutesOfDay - other.minutesOfDay;

  @override
  List<Object?> get props => [hour, minute];

  @override
  String toString() => hhmm;
}
