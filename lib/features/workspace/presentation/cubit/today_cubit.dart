import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/workspace/domain/today_models.dart';
import 'package:findo_erp/features/workspace/domain/today_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Which variant of the "Today" tab to show (prototype: `today()`).
enum TodayAudience {
  /// "يومي": shift card, my tasks today.
  employee(HomeCollection.tasks),

  /// "نظرة اليوم": project progress, items awaiting my decision.
  manager(HomeCollection.approvals);

  const TodayAudience(this.collection);

  final HomeCollection collection;
}

final class TodayState extends Equatable {
  const TodayState({
    required this.audience,
    this.status = LoadStatus.loading,
    this.desk,
    this.counts,
    this.project,
    this.extras,
    this.failure,
  });

  final TodayAudience audience;
  final LoadStatus status;
  final HomeDesk? desk;

  /// Each section below is optional: `null` hides it instead of failing the tab.
  final TodayCounts? counts;
  final FocusProject? project;
  final TodayExtras? extras;
  final Failure? failure;

  @override
  List<Object?> get props => [
    audience,
    status,
    desk,
    counts,
    project,
    extras,
    failure,
  ];
}

/// Loads the "Today" tab. The shift card on the employee variant comes from
/// `AttendanceCubit`; badge numbers from `NavBadgesCubit`.
final class TodayCubit extends Cubit<TodayState> {
  TodayCubit(this.repository, {required TodayAudience audience})
    : super(TodayState(audience: audience));

  final TodayRepository repository;
  int _request = 0;

  Future<void> load({bool preserve = false}) async {
    if (isClosed) return;
    final ticket = ++_request;
    final audience = state.audience;
    if (!preserve || state.desk == null) emit(TodayState(audience: audience));
    final (desk, counts, extras, project) = await (
      repository.home(audience.collection),
      repository.counts(),
      repository.extras(),
      audience == TodayAudience.manager
          ? repository.focusProject()
          : Future.value(const Ok<FocusProject?>(null)),
    ).wait;
    if (isClosed || ticket != _request) return;
    switch (desk) {
      case Ok(:final value):
        emit(
          TodayState(
            audience: audience,
            status: LoadStatus.ready,
            desk: value,
            counts: _valueOrNull(counts),
            extras: _valueOrNull(extras),
            project: _valueOrNull<FocusProject?>(project),
          ),
        );
      case Err(:final failure):
        emit(
          preserve && state.desk != null
              ? state
              : TodayState(
                  audience: audience,
                  status: LoadStatus.failure,
                  failure: failure,
                ),
        );
    }
  }

  static T? _valueOrNull<T>(Result<T> result) =>
      result is Ok<T> ? result.value : null;
}
