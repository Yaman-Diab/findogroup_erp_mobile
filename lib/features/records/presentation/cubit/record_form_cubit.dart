import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class RecordFormState extends Equatable {
  const RecordFormState({
    required this.values,
    required this.initial,
    this.status = LoadStatus.loading,
    this.refs = const {},
    this.errors = const {},
    this.submitting = false,
    this.dirty = false,
    this.conflict = false,
    this.failure,
    this.saveFailure,
    this.savedId,
    this.revision = 0,
  });

  final Map<String, Object?> values;
  final Map<String, Object?> initial;
  final LoadStatus status;
  final RecordRefs refs;
  final Map<String, String> errors;
  final bool submitting;
  final bool dirty;
  final bool conflict;
  final Failure? failure;
  final Failure? saveFailure;
  final String? savedId;
  final int revision;

  bool get hasErrors => errors.isNotEmpty;

  RecordRef? relationRef(FieldDef field) {
    final entityKey = field.entityKey;
    final id = values[field.key];
    if (entityKey == null || id is! String) return null;
    return refs[entityKey]?[id];
  }

  RecordFormState copyWith({
    Map<String, Object?>? values,
    Map<String, Object?>? initial,
    LoadStatus? status,
    RecordRefs? refs,
    Map<String, String>? errors,
    bool? submitting,
    bool? dirty,
    bool? conflict,
    Failure? failure,
    Failure? saveFailure,
    String? savedId,
    int? revision,
    bool clearFailure = false,
    bool clearSaveFailure = false,
  }) => RecordFormState(
    values: values ?? this.values,
    initial: initial ?? this.initial,
    status: status ?? this.status,
    refs: refs ?? this.refs,
    errors: errors ?? this.errors,
    submitting: submitting ?? this.submitting,
    dirty: dirty ?? this.dirty,
    conflict: conflict ?? this.conflict,
    failure: clearFailure ? null : failure ?? this.failure,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
    savedId: savedId ?? this.savedId,
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [
    values,
    initial,
    status,
    refs,
    errors,
    submitting,
    dirty,
    conflict,
    failure,
    saveFailure,
    savedId,
    revision,
  ];
}

final class RecordFormCubit extends Cubit<RecordFormState> {
  RecordFormCubit(
    this.config,
    this.repository, {
    this.id,
    Map<String, Object?> prefill = const {},
  }) : super(
         RecordFormState(
           status: id == null ? LoadStatus.ready : LoadStatus.loading,
           values: _seed(config, id == null ? prefill : const {}),
           initial: _seed(config, id == null ? prefill : const {}),
         ),
       );

  final EntityConfig config;
  final RecordsRepository repository;
  final String? id;

  int _lockVersion = 0;
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?[0-9][0-9\s\-()]{5,19}$');

  bool get isEdit => id != null;

  static Map<String, Object?> _seed(
    EntityConfig config,
    Map<String, Object?> source,
  ) => {
    for (final field in config.fields)
      if (source.containsKey(field.key)) field.key: source[field.key],
  };

  Future<void> load() async {
    if (isClosed) return;
    if (id == null) {
      await _resolvePrefill();
      return;
    }
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    final reply = await repository.get(config.key, id!);
    if (isClosed) return;
    switch (reply) {
      case Ok(:final value):
        _lockVersion = value.data.lockVersion;
        final values = _seed(config, value.data.values);
        emit(
          RecordFormState(
            status: LoadStatus.ready,
            values: values,
            initial: Map<String, Object?>.of(values),
            refs: value.refs,
            revision: state.revision + 1,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _resolvePrefill() async {
    final relations = config.fields.where(
      (field) =>
          field.type == FieldType.relation && state.values[field.key] is String,
    );
    if (relations.isEmpty) return;
    final refs = <String, Map<String, RecordRef>>{
      for (final entry in state.refs.entries)
        entry.key: Map<String, RecordRef>.of(entry.value),
    };
    for (final field in relations) {
      final entityKey = field.entityKey!;
      final reply = await repository.options(entityKey);
      if (isClosed) return;
      if (reply case Ok(:final value)) {
        final selected = state.values[field.key];
        for (final ref in value) {
          if (ref.id == selected) {
            refs[entityKey] = {...?refs[entityKey], ref.id: ref};
            break;
          }
        }
      }
    }
    emit(state.copyWith(refs: refs));
  }

  void setValue(String key, Object? value) {
    final values = Map<String, Object?>.of(state.values);
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
    _update(values, _clearError(key));
  }

  void selectRelation(FieldDef field, RecordRef? ref) {
    final values = Map<String, Object?>.of(state.values);
    final refs = <String, Map<String, RecordRef>>{
      for (final entry in state.refs.entries)
        entry.key: Map<String, RecordRef>.of(entry.value),
    };
    final entityKey = field.entityKey;
    if (ref == null) {
      values.remove(field.key);
    } else {
      values[field.key] = ref.id;
      if (entityKey != null) {
        refs[entityKey] = {...?refs[entityKey], ref.id: ref};
      }
    }
    final errors = _clearError(field.key);
    emit(
      state.copyWith(
        values: values,
        refs: refs,
        errors: errors,
        dirty: !_equals(values, state.initial),
      ),
    );
  }

  void _update(Map<String, Object?> values, Map<String, String> errors) {
    emit(
      state.copyWith(
        values: values,
        errors: errors,
        dirty: !_equals(values, state.initial),
      ),
    );
  }

  Map<String, String> _clearError(String key) {
    if (!state.errors.containsKey(key)) return state.errors;
    return Map<String, String>.of(state.errors)..remove(key);
  }

  Map<String, String> validate() {
    final errors = <String, String>{};
    for (final key in config.requiredOnCreate) {
      if (_missing(state.values[key])) errors[key] = 'common.required_field';
    }
    for (final field in config.fields) {
      final value = state.values[field.key];
      switch (field.type) {
        case FieldType.email:
          if (!_missing(value) &&
              value is String &&
              !_email.hasMatch(value.trim())) {
            errors[field.key] = 'common.form_invalid_email';
          }
        case FieldType.phone:
          if (!_missing(value) &&
              value is String &&
              !_phone.hasMatch(value.trim())) {
            errors[field.key] = 'common.form_invalid_phone';
          }
        case FieldType.percent:
          final number = _number(value);
          if (number != null && (number < 0 || number > 100)) {
            errors[field.key] = 'common.form_invalid_percent';
          }
        case FieldType.number:
          final number = _number(value);
          if (field.key == 'hours' &&
              number != null &&
              (number < 0 || number > 24)) {
            errors[field.key] = 'common.form_invalid_hours';
          }
        default:
          break;
      }
    }
    if (config.field('date')?.type == FieldType.date &&
        config.field('end')?.type == FieldType.date) {
      final start = _date(state.values['date']);
      final end = _date(state.values['end']);
      if (start != null && end != null && end.isBefore(start)) {
        errors['end'] = 'common.form_invalid_range';
      }
    }
    return errors;
  }

  Future<bool> submit() async {
    if (isClosed ||
        state.submitting ||
        state.conflict ||
        state.status != LoadStatus.ready) {
      return false;
    }
    final errors = validate();
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return false;
    }
    emit(
      state.copyWith(
        submitting: true,
        errors: const {},
        clearSaveFailure: true,
      ),
    );
    final Result<RecordDto> reply;
    if (id == null) {
      reply = await repository.create(config.key, state.values);
    } else {
      reply = await repository.update(
        config.key,
        id!,
        state.values,
        lockVersion: _lockVersion,
      );
    }
    if (isClosed) return false;
    switch (reply) {
      case Ok(:final value):
        _lockVersion = value.lockVersion;
        emit(
          state.copyWith(
            submitting: false,
            status: LoadStatus.ready,
            values: Map<String, Object?>.of(value.values),
            initial: Map<String, Object?>.of(value.values),
            dirty: false,
            conflict: false,
            savedId: value.id,
            revision: state.revision + 1,
            clearSaveFailure: true,
          ),
        );
        return true;
      case Err(:final failure):
        switch (failure) {
          case Validation(:final fieldErrors):
            emit(state.copyWith(submitting: false, errors: fieldErrors));
          case Conflict():
            emit(state.copyWith(submitting: false, conflict: true));
          default:
            emit(state.copyWith(submitting: false, saveFailure: failure));
        }
        return false;
    }
  }

  Future<void> reloadAndReapply() async {
    final recordId = id;
    if (isClosed || recordId == null || !state.conflict) return;
    final reply = await repository.get(config.key, recordId);
    if (isClosed) return;
    switch (reply) {
      case Ok(:final value):
        _lockVersion = value.data.lockVersion;
        final refs = <String, Map<String, RecordRef>>{
          for (final entry in state.refs.entries)
            entry.key: Map<String, RecordRef>.of(entry.value),
        };
        for (final entry in value.refs.entries) {
          refs[entry.key] = {...?refs[entry.key], ...entry.value};
        }
        emit(
          state.copyWith(
            refs: refs,
            conflict: false,
            revision: state.revision + 1,
            clearSaveFailure: true,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(saveFailure: failure));
    }
  }

  static bool _missing(Object? value) => switch (value) {
    null => true,
    final String text => text.trim().isEmpty,
    final List<Object?> list => list.isEmpty,
    _ => false,
  };

  static num? _number(Object? value) => switch (value) {
    final num number when number.isFinite => number,
    final String text => num.tryParse(text.trim()),
    _ => null,
  };

  static DateTime? _date(Object? value) => switch (value) {
    final String text => DateTime.tryParse(text),
    _ => null,
  };

  static bool _equals(Object? a, Object? b) {
    if (identical(a, b)) return true;
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key) || !_equals(a[key], b[key])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var index = 0; index < a.length; index++) {
        if (!_equals(a[index], b[index])) return false;
      }
      return true;
    }
    return a == b;
  }
}
