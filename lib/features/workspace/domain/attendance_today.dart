import 'package:equatable/equatable.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';

/// Typed shapes of the attendance endpoints.
///
/// `GET /attendance/today` follows the live response captured on 2026-12-11
/// (`openapi.json` only says `{type: object}`); `Record_attendance` follows
/// `docs/api/openapi.json`.
///
/// Every parser accepts `{}` and `[]` alike for empty maps (PHP sends `[]`).

/// `action` of `POST /attendance/punch`.
enum PunchAction {
  checkIn('in'),
  checkOut('out');

  const PunchAction(this.wire);

  final String wire;
}

/// `Brief` = `{ type, id, code, name, status, date }`.
final class Brief extends Equatable {
  const Brief({
    required this.type,
    required this.id,
    required this.code,
    required this.name,
    this.status = 0,
    this.date,
  });

  factory Brief.fromJson(Map<String, Object?> json) => Brief(
    type: _string(json['type']),
    id: _string(json['id']),
    code: _string(json['code']),
    name: _string(json['name']),
    status: _int(json['status']) ?? 0,
    date: _date(json['date']),
  );

  final String type;
  final String id;
  final String code;
  final String name;

  /// Stage index into `catalog.stages`; never compare it to a hard-coded label.
  final int status;
  final DateTime? date;

  @override
  List<Object?> get props => [type, id, code, name, status, date];
}

/// A `Record<attendance>`: fields `employee, date, checkIn, checkOut, notes`
/// plus the base keys. `status` is a stage index of the `attendance` stage set
/// (0 Present · 1 Late · 2 On leave at the time of writing — read labels from
/// the catalog).
final class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.date,
    this.code = '',
    this.status = 0,
    this.lockVersion = 1,
    this.checkIn,
    this.checkOut,
    this.notes,
  });

  factory AttendanceRecord.fromJson(Map<String, Object?> json) =>
      AttendanceRecord(
        id: _string(json['id']),
        code: _string(json['code']),
        employeeId: _string(json['employee']),
        date: _date(json['date']) ?? DateTime(1970),
        status: _int(json['status']) ?? 0,
        lockVersion: _int(json['lock_version']) ?? 1,
        checkIn: ClockTime.tryParse(json['checkIn']),
        checkOut: ClockTime.tryParse(json['checkOut']),
        notes: json['notes'] is String ? json['notes']! as String : null,
      );

  final String id;
  final String code;
  final String employeeId;
  final DateTime date;
  final int status;
  final int lockVersion;
  final ClockTime? checkIn;
  final ClockTime? checkOut;
  final String? notes;

  /// Checked in and not yet out: the shift is still open.
  bool get isOpen => checkIn != null && checkOut == null;

  bool get isClosed => checkIn != null && checkOut != null;

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'employee': employeeId,
    'date': _ymd(date),
    'status': status,
    'lock_version': lockVersion,
    'checkIn': checkIn?.hhmm,
    'checkOut': checkOut?.hhmm,
    'notes': notes,
  };

  @override
  List<Object?> get props => [
    id,
    code,
    employeeId,
    date,
    status,
    lockVersion,
    checkIn,
    checkOut,
    notes,
  ];
}

/// One element of `recent` in `GET /attendance/today`:
/// `{ date, check_in, check_out, status }` (snake_case, unlike `Record_attendance`).
final class AttendanceDaySummary extends Equatable {
  const AttendanceDaySummary({
    required this.date,
    this.checkIn,
    this.checkOut,
    this.status = 0,
  });

  factory AttendanceDaySummary.fromJson(Map<String, Object?> json) =>
      AttendanceDaySummary(
        date: _date(json['date']) ?? DateTime(1970),
        checkIn: ClockTime.tryParse(json['check_in']),
        checkOut: ClockTime.tryParse(json['check_out']),
        status: _int(json['status']) ?? 0,
      );

  final DateTime date;
  final ClockTime? checkIn;
  final ClockTime? checkOut;

  /// Stage index of the `attendance` stage set.
  final int status;

  @override
  List<Object?> get props => [date, checkIn, checkOut, status];
}

/// `geofence: { radius }` — when set, a punch must carry a fresh location fix.
final class Geofence extends Equatable {
  const Geofence({required this.radius});

  static Geofence? tryParse(Object? raw) {
    if (raw is! Map || raw.isEmpty) return null; // null, [] and {} alike
    final radius = _int(raw['radius']);
    return radius == null ? null : Geofence(radius: radius);
  }

  /// Metres around the office.
  final int radius;

  @override
  List<Object?> get props => [radius];
}

/// `GET /attendance/today`.
final class AttendanceToday extends Equatable {
  const AttendanceToday({
    required this.employee,
    required this.onLeave,
    required this.shiftStart,
    required this.lateAfter,
    required this.serverTime,
    this.record,
    this.opens,
    this.cutoff,
    this.recent = const [],
    this.networkOk,
    this.geofence,
    this.pointsEnabled = false,
    this.timezone = 'Africa/Cairo',
  });

  factory AttendanceToday.fromJson(Map<String, Object?> json) {
    final record = json['record'];
    final employee = json['employee'];
    return AttendanceToday(
      employee: employee is Map<String, Object?> && employee.isNotEmpty
          ? Brief.fromJson(employee)
          : const Brief(type: 'employees', id: '', code: '', name: ''),
      record: record is Map<String, Object?> && record.isNotEmpty
          ? AttendanceRecord.fromJson(record)
          : null,
      onLeave: json['on_leave'] == true,
      shiftStart: ClockTime.tryParse(json['shift_start']) ?? _midnight,
      lateAfter: ClockTime.tryParse(json['late_after']) ?? _midnight,
      opens: ClockTime.tryParse(json['opens']),
      cutoff: ClockTime.tryParse(json['cutoff']),
      recent: json['recent'] is List
          ? [
              for (final row in json['recent']! as List)
                if (row is Map<String, Object?>)
                  AttendanceDaySummary.fromJson(row),
            ]
          : const [],
      networkOk: json['network_ok'] is bool
          ? json['network_ok']! as bool
          : null,
      geofence: Geofence.tryParse(json['geofence']),
      pointsEnabled: json['points_enabled'] == true,
      serverTime: ServerTime.parse(_string(json['server_time'])),
      timezone: _string(json['timezone'], fallback: 'Africa/Cairo'),
    );
  }

  static const _midnight = ClockTime(0, 0);

  final Brief employee;

  /// Today's row, or yesterday's still-open overnight shift.
  final AttendanceRecord? record;
  final bool onLeave;
  final ClockTime shiftStart;
  final ClockTime lateAfter;

  /// Self check-in closes at this time; `null` = no cut-off.
  final ClockTime? cutoff;

  /// When self check-in opens; `null` = no opening time.
  final ClockTime? opens;

  /// The employee's latest days with a row (today excluded), newest first.
  final List<AttendanceDaySummary> recent;

  /// `null` = no office-network restriction.
  final bool? networkOk;
  final Geofence? geofence;
  final bool pointsEnabled;
  final ServerTime serverTime;
  final String timezone;

  bool get requiresLocation => geofence != null;

  @override
  List<Object?> get props => [
    employee,
    record,
    onLeave,
    shiftStart,
    lateAfter,
    opens,
    cutoff,
    recent,
    networkOk,
    geofence,
    pointsEnabled,
    serverTime,
    timezone,
  ];
}

/// The server's clock (`server_time`, ISO 8601 with offset). Use it instead of
/// the phone's clock for anything time-sensitive.
final class ServerTime extends Equatable {
  const ServerTime({required this.instant, required this.offset});

  /// Keeps the wall-clock reading the server sent (`+02:00` for Cairo);
  /// `DateTime.parse` alone would turn it into UTC.
  factory ServerTime.parse(String raw) {
    final instant = DateTime.tryParse(raw)?.toUtc() ?? DateTime.utc(1970);
    final match = RegExp(r'([+-])(\d{2}):?(\d{2})$').firstMatch(raw);
    final offset = match == null
        ? Duration.zero
        : Duration(
                hours: int.parse(match.group(2)!),
                minutes: int.parse(match.group(3)!),
              ) *
              (match.group(1) == '-' ? -1 : 1);
    return ServerTime(instant: instant, offset: offset);
  }

  final DateTime instant;
  final Duration offset;

  /// The time on the office wall clock, as a naive `DateTime`.
  DateTime get wallClock {
    final shifted = instant.add(offset);
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
    );
  }

  ClockTime get clockTime => ClockTime.ofDateTime(wallClock);

  String toIso8601() {
    final wall = wallClock;
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${_ymd(wall)}T${two(wall.hour)}:${two(wall.minute)}:'
        '${two(wall.second)}$sign${two(abs.inHours)}:${two(abs.inMinutes % 60)}';
  }

  @override
  List<Object?> get props => [instant, offset];
}

/// A location fix sent with a punch when `geofence` is set.
final class GeoFix extends Equatable {
  const GeoFix({required this.lat, required this.lng, required this.accuracy});

  final double lat;
  final double lng;

  /// Metres.
  final double accuracy;

  @override
  List<Object?> get props => [lat, lng, accuracy];
}

/// Body of `POST /attendance/punch` plus its `Idempotency-Key` header.
final class PunchRequest extends Equatable {
  const PunchRequest({
    required this.action,
    required this.idempotencyKey,
    this.lat,
    this.lng,
    this.accuracy,
  });

  final PunchAction action;

  /// One UUID per tap, reused when retrying the same tap.
  final String idempotencyKey;
  final double? lat;
  final double? lng;
  final double? accuracy;

  bool get hasLocation => lat != null && lng != null;

  Map<String, Object?> toJson() => {
    'action': action.wire,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (accuracy != null) 'accuracy': accuracy,
  };

  @override
  List<Object?> get props => [action, idempotencyKey, lat, lng, accuracy];
}

String _string(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

int? _int(Object? value) => switch (value) {
  final int v => v,
  final num v when v == v.truncate() => v.toInt(),
  final String v => int.tryParse(v),
  _ => null,
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
    '-${d.day.toString().padLeft(2, '0')}';
