import 'package:bloc_test/bloc_test.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/workspace/data/fake_attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

FakeAttendanceRepository _repo(AttendanceScenario scenario) =>
    FakeAttendanceRepository(
      clock: FixedClock(DateTime(2026, 12, 11)),
      scenario: scenario,
      latency: Duration.zero,
    );

/// Records the keys it receives and answers with a scripted result.
final class _RecordingRepository implements AttendanceRepository {
  _RecordingRepository(this._inner);

  final FakeAttendanceRepository _inner;
  final keys = <String>[];
  final List<Result<void>> scripted = [];

  @override
  Future<Result<void>> punch(PunchRequest request) {
    keys.add(request.idempotencyKey);
    if (scripted.isNotEmpty) return Future.value(scripted.removeAt(0));
    return _inner.punch(request);
  }

  @override
  Future<Result<AttendanceToday>> today() => _inner.today();

  @override
  Future<Result<AttendanceWeek>> week() => _inner.week();

  @override
  Future<Result<ShiftExtras>> shiftExtras() => _inner.shiftExtras();
}

Future<AttendanceCubit> _loaded(AttendanceScenario scenario) async {
  final cubit = AttendanceCubit(_repo(scenario));
  await cubit.load();
  return cubit;
}

void main() {
  group('phase and offered action follow the server answer', () {
    final cases = {
      AttendanceScenario.ready: (ShiftPhase.ready, PunchAction.checkIn),
      AttendanceScenario.late: (ShiftPhase.late, PunchAction.checkIn),
      AttendanceScenario.early: (ShiftPhase.early, null),
      AttendanceScenario.checkedIn: (
        ShiftPhase.checkedIn,
        PunchAction.checkOut,
      ),
      AttendanceScenario.closed: (ShiftPhase.completed, null),
      AttendanceScenario.cutoff: (ShiftPhase.cutoff, null),
      AttendanceScenario.onLeave: (ShiftPhase.onLeave, null),
      AttendanceScenario.location: (ShiftPhase.ready, PunchAction.checkIn),
    };
    for (final entry in cases.entries) {
      test(entry.key.name, () async {
        final cubit = await _loaded(entry.key);
        expect(cubit.state.status, LoadStatus.ready);
        expect(cubit.state.phase, entry.value.$1);
        expect(cubit.state.nextAction, entry.value.$2);
        expect(cubit.state.week?.days, hasLength(7));
        await cubit.close();
      });
    }

    test('geofence asks the UI for a location fix', () async {
      final cubit = await _loaded(AttendanceScenario.location);
      expect(cubit.state.needsLocation, isTrue);
      await cubit.close();
    });

    test('shown time is the check-in time once checked in', () async {
      final cubit = await _loaded(AttendanceScenario.checkedIn);
      expect(cubit.state.shownTime, const ClockTime(9, 58));
      await cubit.close();
    });
  });

  blocTest<AttendanceCubit, AttendanceState>(
    'offline load fails with Offline',
    build: () => AttendanceCubit(_repo(AttendanceScenario.network)),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<AttendanceState>().having(
        (s) => s.status,
        'status',
        LoadStatus.loading,
      ),
      isA<AttendanceState>()
          .having((s) => s.status, 'status', LoadStatus.failure)
          .having((s) => s.failure, 'failure', isA<Offline>()),
    ],
  );

  test('check in then check out moves the phase', () async {
    final repo = _repo(AttendanceScenario.ready);
    final cubit = AttendanceCubit(repo);
    await cubit.load();

    expect(await cubit.punch(PunchAction.checkIn), isTrue);
    expect(cubit.state.phase, ShiftPhase.checkedIn);
    expect(cubit.state.nextAction, PunchAction.checkOut);

    repo.wallTime = const ClockTime(18, 2);
    expect(await cubit.punch(PunchAction.checkOut), isTrue);
    expect(cubit.state.phase, ShiftPhase.completed);
    expect(cubit.state.shownTime, const ClockTime(18, 2));
    expect(cubit.state.punching, isFalse);
    await cubit.close();
  });

  test('a refusal keeps the server message on action', () async {
    final cubit = await _loaded(AttendanceScenario.location);
    expect(await cubit.punch(PunchAction.checkIn), isFalse);
    final failure = cubit.state.punchFailure;
    expect(failure, isA<Validation>());
    expect(
      (failure! as Validation).fieldErrors['action'],
      PunchErrors.locationRequired,
    );

    const fix = GeoFix(lat: 30.04, lng: 31.23, accuracy: 12);
    expect(await cubit.punch(PunchAction.checkIn, fix: fix), isTrue);
    expect(cubit.state.punchFailure, isNull);
    await cubit.close();
  });

  test(
    'a dropped connection reuses the key; a server answer ends it',
    () async {
      final repo = _RecordingRepository(_repo(AttendanceScenario.ready));
      var n = 0;
      final cubit = AttendanceCubit(repo, newKey: () => 'key-${++n}');
      await cubit.load();

      repo.scripted.add(const Err(Offline()));
      expect(await cubit.punch(PunchAction.checkIn), isFalse);
      expect(cubit.state.punchFailure, isA<Offline>());
      expect(await cubit.punch(PunchAction.checkIn), isTrue);
      expect(repo.keys, ['key-1', 'key-1']);

      // Server refused (already in): the next tap gets a fresh key.
      expect(await cubit.punch(PunchAction.checkIn), isFalse);
      expect(await cubit.punch(PunchAction.checkIn), isFalse);
      expect(repo.keys.skip(2), ['key-2', 'key-3']);
      await cubit.close();
    },
  );

  test('dismissPunchFailure clears the message', () async {
    final cubit = await _loaded(AttendanceScenario.cutoff);
    await cubit.punch(PunchAction.checkIn);
    expect(cubit.state.punchFailure, isNotNull);
    cubit.dismissPunchFailure();
    expect(cubit.state.punchFailure, isNull);
    await cubit.close();
  });
}
