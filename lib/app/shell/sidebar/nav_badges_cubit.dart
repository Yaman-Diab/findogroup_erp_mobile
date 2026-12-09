import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/data/counts_source.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class NavBadgesState extends Equatable {
  const NavBadgesState({
    this.status = LoadStatus.loading,
    this.counts = const NavCounts(),
  });

  final LoadStatus status;
  final NavCounts counts;

  NavBadgesState copyWith({LoadStatus? status, NavCounts? counts}) {
    return NavBadgesState(
      status: status ?? this.status,
      counts: counts ?? this.counts,
    );
  }

  @override
  List<Object?> get props => [status, counts];
}

final class NavBadgesCubit extends Cubit<NavBadgesState> {
  NavBadgesCubit(this.source) : super(const NavBadgesState());

  final CountsSource source;
  bool _refreshing = false;

  Future<void> refresh() async {
    if (_refreshing || isClosed) return;
    _refreshing = true;
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await source.load();
    _refreshing = false;
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.ready, counts: value));
      case Err():
        emit(state.copyWith(status: LoadStatus.failure));
    }
  }
}
