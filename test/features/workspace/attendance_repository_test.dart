import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/id/uuid.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/data/fake_attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';
import 'package:flutter_test/flutter_test.dart';

/// The live `GET /attendance/today` body captured on 2026-12-11, with the
/// person's id, code and name replaced.
const _liveToday = {
  'employee': {
    'type': 'employees',
    'id': '01aaaaaaaaaaaaaaaaaaaaaaaa',
    'code': 'EMP-00000',
    'name': 'Employee',
    'status': 0,
    'date': null,
  },
  'record': null,
  'on_leave': false,
  'shift_start': '10:00',
  'late_after': '10:30',
  'opens': '09:00',
  'cutoff': '12:00',
  'network_ok': null,
  'geofence': null,
  'points_enabled': false,
  'recent': [
    {
      'date': '2026-12-10',
      'check_in': '10:57',
      'check_out': '20:25',
      'status': 1,
    },
    {
      'date': '2026-12-08',
      'check_in': '10:47',
      'check_out': '16:52',
      'status': 1,
    },
  ],
  'server_time': '2026-12-11T15:47:33+02:00',
  'timezone': 'Africa/Cairo',
};

void main() {
  group('AttendanceToday.fromJson', () {
    test('parses the live response', () {
      final today = AttendanceToday.fromJson(_liveToday);

      expect(today.record, isNull);
      expect(today.onLeave, isFalse);
      expect(today.opens, const ClockTime(9, 0));
      expect(today.shiftStart, const ClockTime(10, 0));
      expect(today.lateAfter, const ClockTime(10, 30));
      expect(today.cutoff, const ClockTime(12, 0));
      expect(today.networkOk, isNull);
      expect(today.geofence, isNull);
      expect(today.pointsEnabled, isFalse);
      expect(today.recent, [
        AttendanceDaySummary(
          date: DateTime(2026, 12, 10),
          checkIn: const ClockTime(10, 57),
          checkOut: const ClockTime(20, 25),
          status: 1,
        ),
        AttendanceDaySummary(
          date: DateTime(2026, 12, 8),
          checkIn: const ClockTime(10, 47),
          checkOut: const ClockTime(16, 52),
          status: 1,
        ),
      ]);
      expect(today.serverTime.clockTime, const ClockTime(15, 47));
      expect(today.serverTime.toIso8601(), '2026-12-11T15:47:33+02:00');
      expect(today.timezone, 'Africa/Cairo');
    });

    test('parses a filled record (Record_attendance of openapi.json)', () {
      final today = AttendanceToday.fromJson({
        ..._liveToday,
        'record': {
          'id': 'r1',
          'code': 'ATT-1',
          'name': 'x',
          'employee': '01aaaaaaaaaaaaaaaaaaaaaaaa',
          'date': '2026-12-11',
          'status': 1,
          'lock_version': 2,
          'checkIn': '10:41',
          'checkOut': null,
          'notes': null,
        },
        'geofence': {'radius': 150},
      });
      expect(today.record?.checkIn, const ClockTime(10, 41));
      expect(today.record?.isOpen, isTrue);
      expect(today.record?.lockVersion, 2);
      expect(today.geofence?.radius, 150);
    });

    test('accepts [] for empty maps and missing optional keys', () {
      final today = AttendanceToday.fromJson({
        'employee': <Object?>[],
        'record': <Object?>[],
        'on_leave': true,
        'shift_start': '09:00',
        'late_after': '09:15',
        'geofence': <Object?>[],
        'server_time': '2026-12-11T08:00:00+02:00',
      });
      expect(today.record, isNull);
      expect(today.geofence, isNull);
      expect(today.cutoff, isNull);
      expect(today.opens, isNull);
      expect(today.recent, isEmpty);
      expect(today.onLeave, isTrue);
    });
  });

  group('FakeAttendanceRepository', () {
    FakeAttendanceRepository repo([
      AttendanceScenario scenario = AttendanceScenario.ready,
    ]) => FakeAttendanceRepository(
      clock: FixedClock(DateTime(2026, 12, 11)),
      scenario: scenario,
      latency: Duration.zero,
    );

    PunchRequest punch(PunchAction action, {String? key, double? lat}) =>
        PunchRequest(
          action: action,
          idempotencyKey: key ?? uuidV4(),
          lat: lat,
          lng: lat == null ? null : 31.2,
          accuracy: lat == null ? null : 12,
        );

    String? refusal(Result<Object?> result) => switch (result) {
      Err(failure: final Validation v) => v.fieldErrors['action'],
      _ => null,
    };

    Future<AttendanceToday> today(FakeAttendanceRepository r) async =>
        ((await r.today()) as Ok<AttendanceToday>).value;

    test('answers in the live shape', () async {
      final r = repo();
      final keys = r.todayJson().keys.toSet();
      expect(keys, _liveToday.keys.toSet());
      expect((await today(r)).opens, FakeAttendanceRepository.opens);
    });

    test('check in then out; today() reflects the stored row', () async {
      final r = repo();
      expect((await today(r)).record, isNull);

      expect(await r.punch(punch(PunchAction.checkIn)), isA<Ok<void>>());
      final afterIn = (await today(r)).record!;
      expect(afterIn.checkIn, const ClockTime(9, 58));
      expect(afterIn.status, 0);

      r.wallTime = const ClockTime(18, 5);
      expect(await r.punch(punch(PunchAction.checkOut)), isA<Ok<void>>());
      final afterOut = (await today(r)).record!;
      expect(afterOut.checkOut, const ClockTime(18, 5));
      expect(afterOut.isClosed, isTrue);
    });

    test('a late check-in is stored with the late stage', () async {
      final r = repo(AttendanceScenario.late);
      await r.punch(punch(PunchAction.checkIn));
      expect((await today(r)).record?.status, 1);
    });

    test('the same Idempotency-Key replays the first answer', () async {
      final r = repo();
      final key = uuidV4();
      expect(
        await r.punch(punch(PunchAction.checkIn, key: key)),
        isA<Ok<void>>(),
      );
      expect(
        await r.punch(punch(PunchAction.checkIn, key: key)),
        isA<Ok<void>>(),
      );
      expect(
        refusal(await r.punch(punch(PunchAction.checkIn))),
        PunchErrors.alreadyIn,
      );
    });

    test('refusals come back as 422 on action', () async {
      Future<String?> tryIn(AttendanceScenario s) async =>
          refusal(await repo(s).punch(punch(PunchAction.checkIn)));
      expect(await tryIn(AttendanceScenario.cutoff), PunchErrors.cutoff);
      expect(await tryIn(AttendanceScenario.onLeave), PunchErrors.onLeave);
      expect(await tryIn(AttendanceScenario.early), PunchErrors.notOpen);
      expect(
        refusal(await repo().punch(punch(PunchAction.checkOut))),
        PunchErrors.noOpenShift,
      );
    });

    test('geofence needs a location fix', () async {
      final r = repo(AttendanceScenario.location);
      expect((await today(r)).requiresLocation, isTrue);
      expect(
        refusal(await r.punch(punch(PunchAction.checkIn))),
        PunchErrors.locationRequired,
      );
      expect(
        await r.punch(punch(PunchAction.checkIn, lat: 30.04)),
        isA<Ok<void>>(),
      );
    });

    test('network scenario fails offline; switching scenario resets', () async {
      final r = repo(AttendanceScenario.network);
      final failed = await r.today();
      expect((failed as Err).failure, isA<Offline>());

      r.scenario = AttendanceScenario.closed;
      expect((await today(r)).record?.checkOut, const ClockTime(18, 1));
    });

    test('week: Saturday to Friday holding today, rows from recent', () async {
      final week = ((await repo().week()) as Ok<AttendanceWeek>).value;
      expect(week.days, hasLength(7));
      expect(week.days.first.date, DateTime(2026, 12, 5)); // Saturday
      expect(week.days.last.date, DateTime(2026, 12, 11)); // Friday = today
      expect(week.todayIndex, 6);
      expect(week.days[5].record?.checkIn, const ClockTime(10, 57));
      expect(week.days[4].record, isNull); // no row two days ago
      expect(week.percent, inInclusiveRange(0, 100));
    });
  });

  test('uuidV4 has the v4 layout', () {
    expect(
      uuidV4(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
