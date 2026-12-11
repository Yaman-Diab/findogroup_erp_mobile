/// One-letter day names for week charts (prototype: س ح ن ث ر خ ج).
///
/// Returns the translation key of [date]'s weekday, e.g.
/// `weekday_letter.sat`.
String weekdayLetterKey(DateTime date) => switch (date.weekday) {
  DateTime.saturday => 'weekday_letter.sat',
  DateTime.sunday => 'weekday_letter.sun',
  DateTime.monday => 'weekday_letter.mon',
  DateTime.tuesday => 'weekday_letter.tue',
  DateTime.wednesday => 'weekday_letter.wed',
  DateTime.thursday => 'weekday_letter.thu',
  _ => 'weekday_letter.fri',
};

/// The Saturday that opens the working week (Saturday → Friday) holding
/// [date]. The time of day is dropped.
DateTime weekStartSaturday(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return DateTime(
    day.year,
    day.month,
    day.day - (day.weekday - DateTime.saturday) % DateTime.daysPerWeek,
  );
}
