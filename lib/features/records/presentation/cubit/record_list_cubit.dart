import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class RecordListState extends Equatable {
  const RecordListState({
    required this.query,
    this.status = LoadStatus.loading,
    this.rows = const [],
    this.refs = const {},
    this.lastPage = 1,
    this.total = 0,
    this.canCreate = false,
    this.loadingMore = false,
    this.refreshing = false,
    this.failure,
  });

  final RecordQuery query;
  final LoadStatus status;
  final List<RecordDto> rows;
  final RecordRefs refs;
  final int lastPage;
  final int total;
  final bool canCreate;
  final bool loadingMore;
  final bool refreshing;
  final Failure? failure;

  bool get hasMore => query.page < lastPage;

  RecordListState copyWith({
    RecordQuery? query,
    LoadStatus? status,
    List<RecordDto>? rows,
    RecordRefs? refs,
    int? lastPage,
    int? total,
    bool? canCreate,
    bool? loadingMore,
    bool? refreshing,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return RecordListState(
      query: query ?? this.query,
      status: status ?? this.status,
      rows: rows ?? this.rows,
      refs: refs ?? this.refs,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      canCreate: canCreate ?? this.canCreate,
      loadingMore: loadingMore ?? this.loadingMore,
      refreshing: refreshing ?? this.refreshing,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    query,
    status,
    rows,
    refs,
    lastPage,
    total,
    canCreate,
    loadingMore,
    refreshing,
    failure,
  ];
}

final class RecordListCubit extends Cubit<RecordListState> {
  RecordListCubit(
    this.config,
    this.repository, [
    RecordQuery query = const RecordQuery(),
  ]) : super(RecordListState(query: query.copyWith(page: 1)));

  final EntityConfig config;
  final RecordsRepository repository;
  Timer? _searchTimer;
  int _request = 0;

  Future<void> load() => _fetch(state.query.copyWith(page: 1));

  Future<void> refresh() =>
      _fetch(state.query.copyWith(page: 1), refreshing: true);

  Future<void> loadMore() {
    if (state.status != LoadStatus.ready ||
        !state.hasMore ||
        state.loadingMore ||
        state.refreshing) {
      return Future<void>.value();
    }
    return _fetch(
      state.query.copyWith(page: state.query.page + 1),
      append: true,
    );
  }

  void search(String value) {
    _searchTimer?.cancel();
    final queryText = value.trim();
    if (queryText == state.query.q) return;
    _searchTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(_fetch(state.query.copyWith(q: queryText, page: 1)));
    });
  }

  Future<void> setStatuses(Set<int> statuses) {
    return _fetch(
      state.query.copyWith(statuses: Set.unmodifiable(statuses), page: 1),
    );
  }

  Future<void> setMine(bool mine) {
    return _fetch(state.query.copyWith(mine: mine, page: 1));
  }

  Future<void> setSort(String field, SortDirection direction) {
    return _fetch(state.query.copyWith(sort: field, dir: direction, page: 1));
  }

  Future<void> _fetch(
    RecordQuery query, {
    bool append = false,
    bool refreshing = false,
  }) async {
    if (isClosed) return;
    final request = ++_request;
    if (append) {
      emit(state.copyWith(loadingMore: true, clearFailure: true));
    } else if (refreshing && state.status == LoadStatus.ready) {
      emit(
        state.copyWith(
          refreshing: true,
          loadingMore: false,
          clearFailure: true,
        ),
      );
    } else {
      emit(RecordListState(query: query));
    }

    final reply = await repository.list(config.key, query);
    if (isClosed || request != _request) return;
    switch (reply) {
      case Ok(:final value):
        final rows = append ? _mergeRows(state.rows, value.data) : value.data;
        final refs = append ? _mergeRefs(state.refs, value.refs) : value.refs;
        emit(
          RecordListState(
            query: query.copyWith(
              page: value.meta.page,
              perPage: value.meta.perPage,
            ),
            status: LoadStatus.ready,
            rows: rows,
            refs: refs,
            lastPage: value.meta.lastPage,
            total: value.meta.total,
            canCreate: value.canCreate,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: append ? LoadStatus.ready : LoadStatus.failure,
            loadingMore: false,
            refreshing: false,
            failure: failure,
          ),
        );
    }
  }

  List<RecordDto> _mergeRows(List<RecordDto> existing, List<RecordDto> page) {
    final combined = {
      for (final row in [...existing, ...page]) row.id: row,
    };
    return List.unmodifiable(combined.values);
  }

  RecordRefs _mergeRefs(RecordRefs existing, RecordRefs page) {
    return Map.unmodifiable({
      for (final key in {...existing.keys, ...page.keys})
        key: Map<String, RecordRef>.unmodifiable({
          ...?existing[key],
          ...?page[key],
        }),
    });
  }

  @override
  Future<void> close() {
    _searchTimer?.cancel();
    return super.close();
  }
}
