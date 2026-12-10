import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../domain/records_models.dart';
import '../domain/records_repository.dart';

class RecordDetailState extends Equatable {
  const RecordDetailState({
    this.detail,
    this.loading = true,
    this.busy = false,
    this.failure,
    this.actionFailure,
  });

  final RecordDetail? detail;
  final bool loading;

  /// A write (transition / decision / comment) is in flight.
  final bool busy;

  /// The load failed (full-screen error).
  final Failure? failure;

  /// A write failed (snackbar); the shown record is unchanged. The server's
  /// message is displayed verbatim.
  final Failure? actionFailure;

  RecordDetailState copyWith({
    RecordDetail? detail,
    bool? loading,
    bool? busy,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) =>
      RecordDetailState(
        detail: detail ?? this.detail,
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        failure: clearFailure ? null : (failure ?? this.failure),
        actionFailure:
            clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      );

  @override
  List<Object?> get props => [detail, loading, busy, failure, actionFailure];
}

/// One per open record `(type, id)`. Every write returns the fresh envelope,
/// which replaces the state — the record is never patched locally.
class RecordDetailCubit extends Cubit<RecordDetailState> {
  RecordDetailCubit(this._repository, {required this.type, required this.id})
      : super(const RecordDetailState());

  final RecordsRepository _repository;
  final String type;
  final String id;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final detail = await _repository.detail(type, id);
      if (isClosed) return;
      emit(state.copyWith(detail: detail, loading: false));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  /// The writes answer `true` when the server accepted them.
  Future<bool> transition(int status) =>
      _write(() => _repository.transition(type, id, status));

  Future<bool> decide({required bool approve, String? note}) =>
      _write(() => _repository.decide(type, id, approve: approve, note: note));

  Future<bool> addComment(String body) =>
      _write(() => _repository.addComment(type, id, body));

  void actionFailureShown() =>
      emit(state.copyWith(clearActionFailure: true));

  Future<bool> _write(Future<RecordDetail> Function() action) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true, clearActionFailure: true));
    try {
      final detail = await action();
      if (isClosed) return false;
      emit(state.copyWith(detail: detail, busy: false));
      return true;
    } on ConflictFailure catch (f) {
      // Someone saved first: show the message, then reload the latest copy.
      if (isClosed) return false;
      emit(state.copyWith(busy: false, actionFailure: f));
      await load();
      return false;
    } on Failure catch (f) {
      if (isClosed) return false;
      emit(state.copyWith(busy: false, actionFailure: f));
      return false;
    }
  }
}
