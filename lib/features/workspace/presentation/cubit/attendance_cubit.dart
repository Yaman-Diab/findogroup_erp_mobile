import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/id/uuid.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/clock_time.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How the shift card reads the server's answer. Display only: whether a
/// punch is accepted is always the server's decision (422 on `action`).
enum ShiftPhase {
  /// `on_leave` is true.
  onLeave,

  /// Before `opens`: self check-in is not open yet.
  early,

  /// No row yet, on time.
  ready,

  /// No row yet, server time past `late_after`.
  late,

  /// Checked in, not out.
  checkedIn,

  /// Checked in and out.
  completed,

  /// No row and server time past `cutoff`.
  cutoff,
}

final class AttendanceState extends Equatable {
  const AttendanceState({
    this.status = LoadStatus.loading,
    this.today,
    this.week,
    this.extras = const ShiftExtras(),
    this.failure,
    this.punching = false,
    this.punchFailure,
  });

  final LoadStatus status;
  final AttendanceToday? today;
  final AttendanceWeek? week;
  final ShiftExtras extras;

  /// Why loading failed (e.g. `Offline` → the "network" state of the card).
  final Failure? failure;
  final bool punching;

  /// Why the last punch was refused. A `Validation` carries the server's
  /// message on `fieldErrors['action']`, shown as it is.
  final Failure? punchFailure;

  ShiftPhase? get phase {
    final day = today;
    if (day == null) return null;
    if (day.onLeave) return ShiftPhase.onLeave;
    final record = day.record;
    if (record != null && record.isClosed) return ShiftPhase.completed;
    if (record != null && record.isOpen) return ShiftPhase.checkedIn;
    final now = day.serverTime.clockTime;
    final cutoff = day.cutoff;
    if (cutoff != null && now.isAfter(cutoff)) return ShiftPhase.cutoff;
    final opens = day.opens;
    if (opens != null && now.isBefore(opens)) return ShiftPhase.early;
    if (now.isAfter(day.lateAfter)) return ShiftPhase.late;
    return ShiftPhase.ready;
  }

  /// The punch the card offers, or `null` when it offers none.
  PunchAction? get nextAction => switch (phase) {
    ShiftPhase.ready || ShiftPhase.late => PunchAction.checkIn,
    ShiftPhase.checkedIn => PunchAction.checkOut,
    _ => null,
  };

  /// `geofence` is set: the UI must get a location fix before punching.
  bool get needsLocation => today?.requiresLocation ?? false;

  /// The time the card shows: the check-in or check-out time once punched,
  /// otherwise the server time at the last load.
  ClockTime? get shownTime {
    final day = today;
    if (day == null) return null;
    return switch (phase) {
      ShiftPhase.checkedIn => day.record?.checkIn,
      ShiftPhase.completed => day.record?.checkOut,
      _ => day.serverTime.clockTime,
    };
  }

  AttendanceState copyWith({
    LoadStatus? status,
    AttendanceToday? today,
    AttendanceWeek? week,
    ShiftExtras? extras,
    Failure? failure,
    bool? punching,
    Failure? punchFailure,
    bool clearPunchFailure = false,
  }) => AttendanceState(
    status: status ?? this.status,
    today: today ?? this.today,
    week: week ?? this.week,
    extras: extras ?? this.extras,
    failure: failure ?? this.failure,
    punching: punching ?? this.punching,
    punchFailure: clearPunchFailure ? null : punchFailure ?? this.punchFailure,
  );

  @override
  List<Object?> get props => [
    status,
    today,
    week,
    extras,
    failure,
    punching,
    punchFailure,
  ];
}

final class AttendanceCubit extends Cubit<AttendanceState> {
  AttendanceCubit(this.repository, {this.newKey = uuidV4})
    : super(const AttendanceState());

  final AttendanceRepository repository;

  /// Makes `Idempotency-Key` values; replaceable in tests.
  final String Function() newKey;

  /// One `Idempotency-Key` per tap, kept until the server has answered so a
  /// retry after a dropped connection cannot punch twice.
  final Map<PunchAction, String> _pendingKeys = {};
  int _request = 0;

  /// [preserve] keeps the current content on screen while reloading
  /// (pull-to-refresh, app resume, after a punch).
  Future<void> load({bool preserve = false}) async {
    if (isClosed) return;
    final ticket = ++_request;
    if (!preserve || state.today == null) emit(const AttendanceState());
    final (today, week, extras) = await (
      repository.today(),
      repository.week(),
      repository.shiftExtras(),
    ).wait;
    if (isClosed || ticket != _request) return;
    switch (today) {
      case Ok(:final value):
        emit(
          AttendanceState(
            status: LoadStatus.ready,
            today: value,
            // The chart and the FAKE extras are optional: keep the card even
            // when they fail.
            week: week is Ok<AttendanceWeek> ? week.value : state.week,
            extras: extras is Ok<ShiftExtras> ? extras.value : state.extras,
          ),
        );
      case Err(:final failure):
        emit(
          preserve && state.today != null
              ? state.copyWith(failure: failure)
              : AttendanceState(status: LoadStatus.failure, failure: failure),
        );
    }
  }

  /// Punches [action]; returns `true` when the server accepted it.
  Future<bool> punch(PunchAction action, {GeoFix? fix}) async {
    if (isClosed || state.punching || state.today == null) return false;
    emit(state.copyWith(punching: true, clearPunchFailure: true));
    final key = _pendingKeys.putIfAbsent(action, newKey);
    final result = await repository.punch(
      PunchRequest(
        action: action,
        idempotencyKey: key,
        lat: fix?.lat,
        lng: fix?.lng,
        accuracy: fix?.accuracy,
      ),
    );
    if (isClosed) return false;
    switch (result) {
      case Ok():
        _pendingKeys.remove(action);
        // The 200 body is not specified: reload today's state instead.
        await load(preserve: true);
        if (!isClosed) emit(state.copyWith(punching: false));
        return true;
      case Err(:final failure):
        // The server answered (422/403/409): this tap is over. Otherwise keep
        // the key so "retry" replays the same tap.
        if (failure is! Offline && failure is! Server) {
          _pendingKeys.remove(action);
        }
        emit(state.copyWith(punching: false, punchFailure: failure));
        return false;
    }
  }

  void dismissPunchFailure() {
    if (!isClosed && state.punchFailure != null) {
      emit(state.copyWith(clearPunchFailure: true));
    }
  }
}
