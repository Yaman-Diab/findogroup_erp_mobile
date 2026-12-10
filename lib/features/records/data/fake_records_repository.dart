import 'dart:async';
import 'dart:math' as math;

import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/error/failure_mapper.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_record_store.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/data/record_asset_source.dart';
import 'package:findo_erp/features/records/data/record_filter.dart';
import 'package:findo_erp/features/records/data/record_rules.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';

final class FakeRecordsRepository implements RecordsRepository {
  FakeRecordsRepository({
    required EntityRegistry registry,
    required RecordLoader load,
    required this.clock,
    required this.behavior,
  }) : _store = MockRecordStore(registry, load);

  final MockRecordStore _store;
  final Clock clock;
  final MockBehavior behavior;

  Future<Result<T>> _run<T>(
    String key,
    Future<Result<T>> Function(EntityConfig, MockSession) operation,
  ) async {
    final actor = behavior.session;
    final offline = behavior.offline;
    final fail = !offline && behavior.failNext;
    if (fail) behavior.failNext = false;
    if (behavior.latency > Duration.zero) {
      await Future<void>.delayed(behavior.latency);
    }
    if (offline) {
      return Err<T>(const Offline());
    }
    if (fail) {
      return Err<T>(const Server(503));
    }

    final entity = _store.registry[key];
    if (entity == null) {
      return Err<T>(const NotFound());
    }
    if (actor.scope(key, RecordAction.view) == null) {
      return Err<T>(const Forbidden());
    }
    try {
      return await operation(entity, actor);
    } on Exception catch (cause, trace) {
      return Err<T>(FailureMapper.fromException(cause, trace));
    }
  }

  Future<Result<T>> _withRecord<T>(
    String key,
    String id,
    FutureOr<Result<T>> Function(
      EntityConfig,
      MockSession,
      RecordCollection,
      RecordDto,
    )
    action,
  ) {
    return _run(key, (entity, actor) async {
      final collection = await _store.collection(key);
      final row = collection.records[id];
      if (row == null) {
        return Err<T>(const NotFound());
      }
      if (!actor.allows(entity, RecordAction.view, row)) {
        return Err<T>(const Forbidden());
      }
      return action(entity, actor, collection, row);
    });
  }

  @override
  Future<Result<RecordsPage>> list(
    String entityKey, [
    RecordQuery query = const RecordQuery(),
  ]) {
    return _run(entityKey, (entity, actor) async {
      final collection = await _store.collection(entityKey);
      var rows = collection.records.values.where(
        (row) => matchesRecord(entity, row, query, actor),
      );
      if (query.q.trim().isNotEmpty) {
        final refs = await _store.refs(entity, rows, actor);
        rows = rows.where((row) => matchesSearch(entity, row, query.q, refs));
      }
      final sort =
          entity.field(query.sort) != null || _systemSorts.contains(query.sort)
          ? query.sort
          : 'updated_at';
      final ordered = rows.toList()
        ..sort((a, b) => compareRecords(a, b, sort, query.dir));
      final page = math.max(1, query.page);
      final perPage = query.perPage.clamp(1, 100).toInt();
      final slice = List<RecordDto>.unmodifiable(
        ordered.skip((page - 1) * perPage).take(perPage),
      );
      return Ok(
        RecordsPage(
          data: slice,
          refs: await _store.refs(entity, slice, actor),
          meta: PageMeta(
            total: ordered.length,
            page: page,
            perPage: perPage,
            lastPage: math.max(1, (ordered.length + perPage - 1) ~/ perPage),
          ),
          canCreate:
              !entity.pickerOnly &&
              actor.scope(entityKey, RecordAction.create) != null,
        ),
      );
    });
  }

  static const _systemSorts = {'code', 'status', 'created_at', 'updated_at'};

  @override
  Future<Result<RecordDetail>> get(String entityKey, String id) {
    return _withRecord(entityKey, id, (entity, actor, collection, row) async {
      return Ok(
        RecordDetail(
          data: row,
          refs: await _store.refs(entity, [row], actor),
          related: await _store.children(entity, id, actor),
          comments: List.unmodifiable(collection.comments[id] ?? const []),
          activity: List.unmodifiable(collection.activity[id] ?? const []),
          abilities: recordAbilities(entity, actor, row),
        ),
      );
    });
  }

  @override
  Future<Result<RecordDto>> create(
    String entityKey,
    Map<String, Object?> fields,
  ) {
    final requested = Map<String, Object?>.of(fields);
    return _run(entityKey, (entity, actor) async {
      if (entity.pickerOnly ||
          actor.scope(entityKey, RecordAction.create) == null) {
        return const Err(Forbidden());
      }
      final values = _editable(entity, requested);
      final failure = _validate(entity, values);
      if (failure != null) {
        return Err(failure);
      }
      final collection = await _store.collection(entityKey);
      final now = clock.now();
      final id = _store.nextId(now);
      final row = RecordDto({
        ...values,
        'id': id,
        'code': '${entityKey.toUpperCase()}-${id.substring(12)}',
        'status': entity.stages.first.index,
        'lock_version': 1,
        'created_by': actor.employeeId,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
      if (!actor.allows(entity, RecordAction.create, row)) {
        return const Err(Forbidden());
      }
      collection.records[id] = row;
      _log(collection, id, actor, ActivityAction.created, now);
      return Ok(row);
    });
  }

  @override
  Future<Result<RecordDto>> update(
    String entityKey,
    String id,
    Map<String, Object?> fields, {
    required int lockVersion,
  }) {
    final requested = Map<String, Object?>.of(fields);
    return _withRecord(entityKey, id, (entity, actor, collection, row) {
      final abilities = recordAbilities(entity, actor, row);
      if (!abilities.edit) {
        return const Err(Forbidden());
      }
      if (row.lockVersion != lockVersion) {
        return const Err(Conflict());
      }

      final patch = _editable(entity, requested);
      if (requested.containsKey('status')) {
        final status = requested['status'];
        if (status is! int ||
            status != row.status && !abilities.transitions.contains(status)) {
          return Err(Validation({'status': 'common.error_validation'}));
        }
        patch['status'] = status;
      }
      final updated = row.withValues(patch);
      if (!actor.allows(entity, RecordAction.edit, updated)) {
        return const Err(Forbidden());
      }
      final failure = _validate(entity, updated.values);
      if (failure != null) {
        return Err(failure);
      }
      return Ok(_save(collection, row, patch, actor, ActivityAction.updated));
    });
  }

  @override
  Future<Result<void>> delete(String entityKey, String id, {int? lockVersion}) {
    return _withRecord(entityKey, id, (entity, actor, collection, row) {
      if (!recordAbilities(entity, actor, row).delete) {
        return const Err(Forbidden());
      }
      if (lockVersion != null && lockVersion != row.lockVersion) {
        return const Err(Conflict());
      }
      collection.records.remove(id);
      collection.comments.remove(id);
      collection.activity.remove(id);
      return const Ok<void>(null);
    });
  }

  @override
  Future<Result<RecordDto>> transition(
    String entityKey,
    String id,
    int status, {
    int? lockVersion,
  }) {
    return _withRecord(entityKey, id, (entity, actor, collection, row) {
      final abilities = recordAbilities(entity, actor, row);
      if (!abilities.edit && !abilities.approve) {
        return const Err(Forbidden());
      }
      if (lockVersion != null && lockVersion != row.lockVersion) {
        return const Err(Conflict());
      }
      if (!abilities.transitions.contains(status)) {
        return Err(Validation({'status': 'common.error_validation'}));
      }
      return Ok(
        _save(
          collection,
          row,
          {'status': status},
          actor,
          ActivityAction.transitioned,
        ),
      );
    });
  }

  @override
  Future<Result<RecordDto>> decide(
    String entityKey,
    String id,
    RecordDecision decision, {
    String? note,
    int? lockVersion,
  }) {
    return _withRecord(entityKey, id, (entity, actor, collection, row) {
      if (!recordAbilities(entity, actor, row).approve) {
        return const Err(Forbidden());
      }
      if (lockVersion != null && lockVersion != row.lockVersion) {
        return const Err(Conflict());
      }
      if ((note?.runes.length ?? 0) > 1000) {
        return Err(Validation({'note': 'common.error_validation'}));
      }
      final approve = decision == RecordDecision.approve;
      return Ok(
        _save(
          collection,
          row,
          {'status': approve ? 2 : 3},
          actor,
          approve ? ActivityAction.approved : ActivityAction.rejected,
          note: note?.trim(),
        ),
      );
    });
  }

  @override
  Future<Result<RecordComment>> addComment(
    String entityKey,
    String id,
    String body,
  ) {
    return _withRecord(entityKey, id, (entity, actor, collection, row) {
      if (!recordAbilities(entity, actor, row).comment) {
        return const Err(Forbidden());
      }
      final text = body.trim();
      if (text.isEmpty) {
        return Err(Validation({'body': 'common.required_field'}));
      }
      final now = clock.now();
      final comment = RecordComment(
        id: _store.nextId(now),
        authorId: actor.employeeId,
        body: text,
        createdAt: now,
      );
      collection.comments.putIfAbsent(id, () => []).add(comment);
      _log(collection, id, actor, ActivityAction.commented, now);
      return Ok(comment);
    });
  }

  @override
  Future<Result<List<RecordRef>>> options(
    String entityKey, {
    String q = '',
    int limit = 50,
  }) async {
    final result = await list(
      entityKey,
      RecordQuery(
        q: q,
        perPage: limit.clamp(1, 50).toInt(),
        sort: 'name',
        dir: SortDirection.asc,
      ),
    );
    return switch (result) {
      Ok(:final value) => Ok(
        List.unmodifiable(value.data.map(RecordRef.fromRecord)),
      ),
      Err(:final failure) => Err(failure),
    };
  }

  Map<String, Object?> _editable(
    EntityConfig entity,
    Map<String, Object?> fields,
  ) => {
    for (final field in entity.fields)
      if (fields.containsKey(field.key)) field.key: fields[field.key],
  };

  Validation? _validate(EntityConfig entity, Map<String, Object?> fields) {
    final errors = {
      for (final key in entity.requiredOnCreate)
        if (_missing(fields[key])) key: 'common.required_field',
    };
    if (fields['name'] == 'FAIL422') {
      errors['name'] = 'common.form_fail422';
    }
    return errors.isEmpty ? null : Validation(errors);
  }

  bool _missing(Object? value) => switch (value) {
    null => true,
    final String text => text.trim().isEmpty,
    final List<Object?> list => list.isEmpty,
    _ => false,
  };

  RecordDto _save(
    RecordCollection collection,
    RecordDto row,
    Map<String, Object?> patch,
    MockSession actor,
    ActivityAction action, {
    String? note,
  }) {
    final now = clock.now();
    final updated = row.withValues({
      ...patch,
      'updated_at': now.toIso8601String(),
      'lock_version': row.lockVersion + 1,
    });
    collection.records[row.id] = updated;
    _log(
      collection,
      row.id,
      actor,
      action,
      now,
      from: row.status,
      to: updated.status,
      note: note,
    );
    return updated;
  }

  void _log(
    RecordCollection collection,
    String id,
    MockSession actor,
    ActivityAction action,
    DateTime now, {
    int? from,
    int? to,
    String? note,
  }) {
    collection.activity
        .putIfAbsent(id, () => [])
        .add(
          RecordActivity(
            action: action,
            authorId: actor.employeeId,
            createdAt: now,
            fromStatus: from == to ? null : from,
            toStatus: from == to ? null : to,
            note: note,
          ),
        );
  }
}
