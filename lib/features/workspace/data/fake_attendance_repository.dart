import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/l10n/weekday_letter.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';

/// The nine shift states of the prototype ("حالات الحضور" sheet). Switching
/// the scenario resets the mock server to that state.
enum AttendanceScenario {
  ready,
  early,
  late,
  checkedIn,
  closed,
  cutoff,
  onLeave,
  location,
  network,
}

/// Messages a refused punch carries on `errors.action`. The real server sends
/// translated text; the mock sends translation keys, like the records mock.
abstract final class PunchErrors {
  static const notOpen = 'attendance.errors.not_open';
  static const cutoff = 'attendance.errors.cutoff';
  static const onLeave = 'attendance.errors.on_leave';
  static const alreadyIn = 'attendance.errors.already_in';
  static const noOpenShift = 'attendance.errors.no_open_shift';
  static const locationRequired = 'attendance.errors.location_required';
}

/// MOCK of `/attendance/*`. It plays the server: it owns the clock, the rules
/// and the stored row, so the Cubit and widgets never decide a rule.
///
/// `today()` answers in the exact shape of the live `GET /attendance/today`
/// (captured 2026-12-11) and goes through the real `fromJson`. Values follow
/// that response: opens 09:00, shift 10:00, late after 10:30, cut-off 12:00.
final class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({
    this.clock = const SystemClock(),
    AttendanceScenario scenario = AttendanceScenario.ready,
    this.latency = const Duration(milliseconds: 300),
  }) {
    this.scenario = scenario;
  }

  static const employeeId = '01kd0000000000000000000003';
  static const opens = ClockTime(9, 0);
  static const shiftStart = ClockTime(10, 0);
  static const lateAfter = ClockTime(10, 30);
  static const cutoff = ClockTime(12, 0);
  static const _shiftEnd = ClockTime(18, 0); // FAKE (missing item 2)

  /// Past days with a row, as `recent` sends them: newest first, gaps for days
  /// without a row (weekend or absence).
  static const _recent = [
    (daysAgo: 1, checkIn: ClockTime(10, 57), checkOut: ClockTime(20, 25)),
    (daysAgo: 3, checkIn: ClockTime(10, 47), checkOut: ClockTime(16, 52)),
    (daysAgo: 4, checkIn: ClockTime(9, 52), checkOut: ClockTime(18, 0)),
    (daysAgo: 5, checkIn: ClockTime(9, 58), checkOut: ClockTime(18, 4)),
  ];

  final Clock clock;
  Duration latency;

  late AttendanceScenario _scenario;
  late ClockTime _wallTime;
  ClockTime? _checkIn;
  ClockTime? _checkOut;
  final Set<String> _replays = {};

  AttendanceScenario get scenario => _scenario;

  set scenario(AttendanceScenario value) {
    _scenario = value;
    _replays.clear();
    _checkIn = null;
    _checkOut = null;
    _wallTime = switch (value) {
      AttendanceScenario.ready => const ClockTime(9, 58),
      AttendanceScenario.early => const ClockTime(8, 45),
      AttendanceScenario.late => const ClockTime(10, 42),
      AttendanceScenario.checkedIn => const ClockTime(14, 20),
      AttendanceScenario.closed => const ClockTime(18, 1),
      AttendanceScenario.cutoff => const ClockTime(12, 30),
      AttendanceScenario.onLeave => const ClockTime(9, 58),
      AttendanceScenario.location => const ClockTime(9, 58),
      AttendanceScenario.network => const ClockTime(9, 58),
    };
    if (value == AttendanceScenario.checkedIn ||
        value == AttendanceScenario.closed) {
      _checkIn = const ClockTime(9, 58);
    }
    if (value == AttendanceScenario.closed) _checkOut = const ClockTime(18, 1);
  }

  /// Moves the mock server's wall clock (e.g. to check out later in a test).
  set wallTime(ClockTime value) => _wallTime = value;

  @override
  Future<Result<AttendanceToday>> today() =>
      _respond(() => Ok(AttendanceToday.fromJson(todayJson())));

  /// The wire body of `GET /attendance/today` for the current state.
  Map<String, Object?> todayJson() {
    final today = _today();
    final checkIn = _checkIn;
    return {
      'employee': {
        'type': 'employees',
        'id': employeeId,
        'code': 'EMP-00003',
        'name': 'Mock Employee',
        'status': 0,
        'date': null,
      },
      'record': checkIn == null
          ? null
          : {
              'id': '01kd00000000000000000000a1',
              'code': 'ATT-02001',
              'name': 'Mock Employee — ${_ymd(today)}',
              'status': checkIn.isAfter(lateAfter) ? 1 : 0,
              'employee': employeeId,
              'date': _ymd(today),
              'checkIn': checkIn.hhmm,
              'checkOut': _checkOut?.hhmm,
              'notes': null,
              'lock_version': _checkOut == null ? 1 : 2,
            },
      'on_leave': _scenario == AttendanceScenario.onLeave,
      'shift_start': shiftStart.hhmm,
      'late_after': lateAfter.hhmm,
      'opens': opens.hhmm,
      'cutoff': cutoff.hhmm,
      'network_ok': null,
      'geofence': _scenario == AttendanceScenario.location
          ? {'radius': 150}
          : null,
      'points_enabled': false,
      'recent': [
        for (final row in _recent)
          {
            'date': _ymd(today.subtract(Duration(days: row.daysAgo))),
            'check_in': row.checkIn.hhmm,
            'check_out': row.checkOut.hhmm,
            'status': row.checkIn.isAfter(lateAfter) ? 1 : 0,
          },
      ],
      'server_time': '${_ymd(today)}T${_wallTime.hhmm}:00+02:00',
      'timezone': 'Africa/Cairo',
    };
  }

  @override
  Future<Result<void>> punch(PunchRequest request) => _respond(() {
    final replayKey = '${request.idempotencyKey}|${request.action.wire}';
    if (_replays.contains(replayKey)) return const Ok(null);

    final refusal = _refusal(request);
    if (refusal != null) return Err(Validation({'action': refusal}));

    switch (request.action) {
      case PunchAction.checkIn:
        _checkIn = _wallTime;
      case PunchAction.checkOut:
        _checkOut = _wallTime;
    }
    _replays.add(replayKey);
    return const Ok(null);
  });

  @override
  Future<Result<AttendanceWeek>> week() => _respond(() {
    final today = AttendanceToday.fromJson(todayJson());
    final date = DateTime(
      today.serverTime.wallClock.year,
      today.serverTime.wallClock.month,
      today.serverTime.wallClock.day,
    );
    final record = today.record;
    // Always the working week Saturday → Friday that holds today.
    final saturday = weekStartSaturday(date);
    final todayIndex = date.difference(saturday).inDays;
    final days = <AttendanceDay>[
      for (var index = 0; index < DateTime.daysPerWeek; index++)
        () {
          final day = DateTime(
            saturday.year,
            saturday.month,
            saturday.day + index,
          );
          final row = index > todayIndex
              ? null // still to come
              : index == todayIndex
              ? (record == null
                    ? null
                    : AttendanceDaySummary(
                        date: day,
                        checkIn: record.checkIn,
                        checkOut: record.checkOut,
                        status: record.status,
                      ))
              : today.recent.where((r) => _sameDay(r.date, day)).firstOrNull;
          return AttendanceDay(date: day, record: row, ratio: _fakeRatio(row));
        }(),
    ];
    // FAKE (item 3): average over the days before today that have a row.
    final worked = days
        .take(todayIndex)
        .where((d) => d.record != null)
        .toList();
    final percent = worked.isEmpty
        ? 0
        : (worked.map((d) => d.ratio).reduce((a, b) => a + b) /
                  worked.length *
                  100)
              .round();
    return Ok(
      AttendanceWeek(
        days: List.unmodifiable(days),
        percent: percent,
        todayIndex: todayIndex,
      ),
    );
  });

  @override
  Future<Result<ShiftExtras>> shiftExtras() =>
      _respond(() => const Ok(ShiftExtras(shiftEnd: _shiftEnd)));

  /// The server's punch rules as `mobile-api.md` describes them, played by the
  /// mock. The "before opening" refusal is an assumption: whether the server
  /// enforces `opens` is an open question to the backend.
  String? _refusal(PunchRequest request) {
    switch (request.action) {
      case PunchAction.checkIn:
        if (_scenario == AttendanceScenario.onLeave) return PunchErrors.onLeave;
        if (_checkIn != null) return PunchErrors.alreadyIn;
        if (_scenario == AttendanceScenario.location && !request.hasLocation) {
          return PunchErrors.locationRequired;
        }
        if (_wallTime.isAfter(cutoff)) return PunchErrors.cutoff;
        if (_wallTime.isBefore(opens)) return PunchErrors.notOpen;
        return null;
      case PunchAction.checkOut:
        if (_checkIn == null || _checkOut != null) {
          return PunchErrors.noOpenShift;
        }
        return null;
    }
  }

  /// FAKE (item 3): worked time over an eight-hour day.
  static double _fakeRatio(AttendanceDaySummary? row) {
    final checkIn = row?.checkIn;
    if (checkIn == null) return 0;
    final checkOut = row?.checkOut;
    if (checkOut == null) return 0.5;
    final minutes = checkOut.minutesOfDay - checkIn.minutesOfDay;
    return (minutes / (8 * 60)).clamp(0.0, 1.0);
  }

  DateTime _today() {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
      '-${d.day.toString().padLeft(2, '0')}';

  Future<Result<T>> _respond<T>(Result<T> Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (_scenario == AttendanceScenario.network) return Err<T>(const Offline());
    return body();
  }
}
