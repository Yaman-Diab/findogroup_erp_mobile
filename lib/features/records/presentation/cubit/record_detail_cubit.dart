import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class RecordDetailState extends Equatable {
  const RecordDetailState({
    this.status = LoadStatus.loading,
    this.detail,
    this.failure,
    this.actionFailure,
    this.busy = false,
  });

  final LoadStatus status;
  final RecordDetail? detail;
  final Failure? failure;
  final Failure? actionFailure;
  final bool busy;

  RecordDetailState copyWith({
    LoadStatus? status,
    RecordDetail? detail,
    Failure? failure,
    Failure? actionFailure,
    bool? busy,
    bool clearActionFailure = false,
  }) => RecordDetailState(
    status: status ?? this.status,
    detail: detail ?? this.detail,
    failure: failure ?? this.failure,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [status, detail, failure, actionFailure, busy];
}

final class RecordDetailCubit extends Cubit<RecordDetailState> {
  RecordDetailCubit(this.config, this.id, this.repository)
    : super(const RecordDetailState());

  final EntityConfig config;
  final String id;
  final RecordsRepository repository;
  int _request = 0;
  bool _acting = false;

  Future<void> load({bool preserve = false}) async {
    if (isClosed) return;
    final ticket = ++_request;
    if (!preserve || state.detail == null) {
      emit(const RecordDetailState());
    }
    final reply = await repository.get(config.key, id);
    if (isClosed || ticket != _request) return;
    switch (reply) {
      case Ok(:final value):
        emit(RecordDetailState(status: LoadStatus.ready, detail: value));
      case Err(:final failure):
        emit(RecordDetailState(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<bool> delete() => _act<void>((detail) {
    if (!detail.abilities.delete) return Future.value(const Err(Forbidden()));
    return repository.delete(
      config.key,
      id,
      lockVersion: detail.data.lockVersion,
    );
  }, refresh: false);

  Future<bool> move(int status) => _act<RecordDto>((detail) {
    if (!detail.abilities.transitions.contains(status)) {
      return Future.value(const Err(Forbidden()));
    }
    return repository.transition(
      config.key,
      id,
      status,
      lockVersion: detail.data.lockVersion,
    );
  });

  Future<bool> decide(RecordDecision decision, String? note) =>
      _act<RecordDto>((detail) {
        if (!detail.abilities.approve) {
          return Future.value(const Err(Forbidden()));
        }
        return repository.decide(
          config.key,
          id,
          decision,
          note: note,
          lockVersion: detail.data.lockVersion,
        );
      });

  Future<bool> _act<T>(
    Future<Result<T>> Function(RecordDetail) operation, {
    bool refresh = true,
  }) async {
    final detail = state.detail;
    if (isClosed ||
        detail == null ||
        _acting ||
        state.actionFailure is Conflict) {
      return false;
    }
    _acting = true;
    emit(state.copyWith(busy: true, clearActionFailure: true));
    try {
      final reply = await operation(detail);
      if (isClosed) return false;
      switch (reply) {
        case Ok():
          if (refresh) {
            await load(preserve: true);
          } else {
            emit(state.copyWith(busy: false));
          }
          return true;
        case Err(:final failure):
          emit(state.copyWith(busy: false, actionFailure: failure));
          return false;
      }
    } finally {
      _acting = false;
    }
  }

  Future<Result<RecordComment>> addComment(String body) async {
    final detail = state.detail;
    if (detail == null || !detail.abilities.comment) {
      return const Err(Forbidden());
    }
    final reply = await repository.addComment(config.key, id, body);
    if (reply is Ok<RecordComment>) await load(preserve: true);
    return reply;
  }
}
