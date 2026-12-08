import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/events/record_change_bus.dart';
import '../domain/records_models.dart';
import '../domain/records_repository.dart';

class RecordListState extends Equatable {
  const RecordListState({
    this.items = const [],
    this.refs = const RefIndex(),
    this.meta,
    this.loading = true,
    this.loadingMore = false,
    this.failure,
    this.query = '',
    this.status,
    this.generation = 0,
  });

  final List<ErpRecord> items;
  final RefIndex refs;
  final PageMeta? meta;

  /// First page in flight (skeleton) — also true while switching filters.
  final bool loading;
  final bool loadingMore;
  final Failure? failure;
  final String query;

  /// Selected stage index; null = all.
  final int? status;

  /// Grows when a fresh result set replaces the list (first load, filter,
  /// search) — not on refresh or paging. The view fades new sets in.
  final int generation;

  bool get hasMore => meta?.hasMore ?? false;

  RecordListState copyWith({
    List<ErpRecord>? items,
    RefIndex? refs,
    PageMeta? meta,
    bool? loading,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    String? query,
    int? status,
    bool clearStatus = false,
    int? generation,
  }) =>
      RecordListState(
        items: items ?? this.items,
        refs: refs ?? this.refs,
        meta: meta ?? this.meta,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        failure: clearFailure ? null : (failure ?? this.failure),
        query: query ?? this.query,
        status: clearStatus ? null : (status ?? this.status),
        generation: generation ?? this.generation,
      );

  @override
  List<Object?> get props => [
        items,
        refs,
        meta,
        loading,
        loadingMore,
        failure,
        query,
        status,
        generation,
      ];
}

/// One per list screen, parameterised by entity [type] (FLUTTER_ARCHITECTURE
/// §5.1): search, stage filter, paging and refresh. [fixedStatuses] / [filters]
/// come from the page definition (e.g. "in review", "Meta campaigns").
class RecordListCubit extends Cubit<RecordListState> {
  RecordListCubit(
    this._repository,
    this._bus, {
    required this.type,
    this.fixedStatuses,
    this.filters = const {},
    this.perPage = 20,
    this.searchDebounce = const Duration(milliseconds: 350),
  }) : super(const RecordListState()) {
    _sub = _bus.stream.listen((e) {
      if (e.type == type) refresh();
    });
  }

  final RecordsRepository _repository;
  final RecordChangeBus _bus;
  final String type;
  final List<int>? fixedStatuses;
  final Map<String, int> filters;
  final int perPage;
  final Duration searchDebounce;

  late final StreamSubscription<RecordChanged> _sub;
  Timer? _debounce;

  /// Ignores answers of requests that were superseded by a newer one.
  int _request = 0;

  List<int>? get _statuses {
    final selected = state.status;
    if (selected != null) return [selected];
    return fixedStatuses;
  }

  Future<void> load() async {
    final id = ++_request;
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final page = await _repository.list(
        type,
        query: state.query,
        statuses: _statuses,
        filters: filters,
        perPage: perPage,
      );
      if (id != _request || isClosed) return;
      emit(state.copyWith(
        items: page.items,
        refs: page.refs,
        meta: page.meta,
        loading: false,
        generation: state.generation + 1,
      ));
    } on Failure catch (f) {
      if (id != _request || isClosed) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  /// Pull-to-refresh: keeps the current rows visible while reloading.
  Future<void> refresh() async {
    final id = ++_request;
    try {
      final page = await _repository.list(
        type,
        query: state.query,
        statuses: _statuses,
        filters: filters,
        perPage: perPage,
      );
      if (id != _request || isClosed) return;
      emit(state.copyWith(
        items: page.items,
        refs: page.refs,
        meta: page.meta,
        loading: false,
        clearFailure: true,
      ));
    } on Failure catch (f) {
      if (id != _request || isClosed) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final id = _request;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.list(
        type,
        query: state.query,
        statuses: _statuses,
        filters: filters,
        page: (state.meta?.page ?? 1) + 1,
        perPage: perPage,
      );
      if (id != _request || isClosed) return;
      emit(state.copyWith(
        items: [...state.items, ...page.items],
        refs: state.refs.merge(page.refs),
        meta: page.meta,
        loadingMore: false,
      ));
    } on Failure catch (f) {
      if (id != _request || isClosed) return;
      emit(state.copyWith(loadingMore: false, failure: f));
    }
  }

  void setStatus(int? status) {
    if (status == state.status) return;
    emit(state.copyWith(status: status, clearStatus: status == null));
    load();
  }

  /// Debounced so each keystroke does not hit the server.
  void setQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      if (query.trim() == state.query) return;
      emit(state.copyWith(query: query.trim()));
      load();
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _sub.cancel();
    return super.close();
  }
}
