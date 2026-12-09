import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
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
