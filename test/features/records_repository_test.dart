import 'dart:convert';
import 'dart:io';

import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeRecordsRepository repository;
  late MockBehavior behavior;
  late Map<String, int> loads;
  final fixture = jsonDecode(
    File('test/fixtures/record_engine.json').readAsStringSync(),
  ) as Map<String, Object?>;

  setUp(() {
    behavior = MockBehavior(latency: Duration.zero);
    loads = {};
    repository = FakeRecordsRepository(
      registry: defaultEntityRegistry,
      clock: FixedClock.mock(),
      behavior: behavior,
      load: (key) async {
        loads.update(key, (value) => value + 1, ifAbsent: () => 1);
        final rows = fixture[key] as List<Object?>? ?? const [];
        return rows.cast<Map<String, Object?>>().map(RecordDto.new).toList();
      },
    );
  });

  test(
    'all entity keys fields stages relations and localized choices are valid',
    () {
      final entities = defaultEntityRegistry.entities;
      expect(entities, hasLength(26));
      expect(entities.map((entity) => entity.key).toSet(), hasLength(26));
      expect(
        entities
            .where((entity) => entity.pickerOnly)
            .map((entity) => entity.key),
        unorderedEquals(['employees', 'campaigns']),
      );
      final labels = <String>[];
      for (final entity in entities) {
        labels.add(entity.labelKey);
        expect(entity.cardFields.length, lessThanOrEqualTo(3));
        for (final name in [...entity.cardFields, ...entity.requiredOnCreate]) {
          expect(entity.field(name), isNotNull, reason: '${entity.key}.$name');
        }
        for (final target in entity.relatedEntities) {
          expect(defaultEntityRegistry[target], isNotNull);
        }
        for (final stage in entity.stages) {
          labels.add(entity.stageKey(stage.index));
        }
        for (final field in entity.fields) {
          labels.add(field.labelKey(entity.key));
          if (field.type == FieldType.relation) {
            expect(defaultEntityRegistry[field.entityKey!], isNotNull);
          }
          for (final option in field.choices) {
            labels.add(field.choiceKey(entity.key, option.value));
          }
        }
      }
      for (final locale in ['ar', 'en']) {
        final catalog = jsonDecode(
          File('assets/translations/$locale.json').readAsStringSync(),
        ) as Map<String, Object?>;
        expect(catalog.keys, containsAll(labels));
      }
    },
  );

  test('matches status, ownership, exact fields, me, null and inclusive date ranges', () async {
    Future<List<String>> ids(RecordQuery query) async =>
        _value(await repository.list('deals', query)).data
            .map((row) => row.id)
            .toList();

    expect(await ids(const RecordQuery(statuses: {0, 5})), [
      'deal-a',
      'deal-c',
    ]);
    expect(await ids(const RecordQuery(mine: true)), ['deal-a']);
    expect(await ids(const RecordQuery(filters: {'owner': 'me'})), ['deal-a']);
    expect(await ids(const RecordQuery(filters: {'status': '2'})), ['deal-b']);
    expect(await ids(const RecordQuery(filters: {'client': '__null__'})), [
      'deal-b',
    ]);
    expect(
      await ids(
        RecordQuery(from: DateTime(2026, 12, 11), to: DateTime(2026, 12, 11)),
      ),
      ['deal-b'],
    );
  });

  test('searches text, codes, stage names and referenced records, then sorts and pages', () async {
    final matching = _value(
      await repository.list('deals', const RecordQuery(q: 'ALPHA lead')),
    );
    expect(matching.data.map((row) => row.id), ['deal-a', 'deal-c']);
    expect(matching.refs['leads']?['lead-a']?.name, 'Alpha lead');
    expect(
      _value(await repository.list('deals', const RecordQuery(q: 'اجتماع')))
          .data
          .single
          .id,
      'deal-b',
    );
    expect(
      _value(
        await repository.list('deals', const RecordQuery(q: 'urgent DEAL-A')),
      ).data.single.id,
      'deal-a',
    );
    final page = _value(
      await repository.list(
        'deals',
        const RecordQuery(
          sort: 'amount',
          dir: SortDirection.asc,
          page: 2,
          perPage: 1,
        ),
      ),
    );
    expect(page.data.single.id, 'deal-a');
    expect(page.meta.total, 3);
    expect(page.meta.page, 2);
    expect(page.meta.perPage, 1);
    expect(page.meta.lastPage, 3);
    expect(loads['deals'], 1);
    expect(loads['leads'], 1);
  });

  test(
    'checks adjacent and terminal pipeline moves and rejects stale writes',
    () async {
      expect(
        await repository.transition('deals', 'deal-a', 3),
        _error<RecordDto, Validation>(),
      );
      final first = _value(
        await repository.transition('deals', 'deal-a', 1, lockVersion: 1),
      );
      expect(first.status, 1);
      expect(first.lockVersion, 2);
      expect(
        await repository.update('deals', first.id, {
          'name': 'Changed',
        }, lockVersion: 1),
        _error<RecordDto, Conflict>(),
      );
      final won = _value(
        await repository.transition('deals', first.id, 5, lockVersion: 2),
      );
      expect(won.status, 5);
      expect(won.lockVersion, 3);
    },
  );

  test(
    'applies approval transitions and decisions, retaining their notes',
    () async {
      const id = 'proposal-a';
      final rejected = _value(
        await repository.decide(
          'proposals',
          id,
          RecordDecision.reject,
          note: 'Requote',
        ),
      );
      expect(rejected.status, 3);
      expect(rejected.lockVersion, 2);
      expect(
        await repository.transition('proposals', id, 2),
        _error<RecordDto, Validation>(),
      );
      expect(_value(await repository.transition('proposals', id, 0)).status, 0);
      expect(_value(await repository.transition('proposals', id, 1)).status, 1);
      final approved = _value(
        await repository.decide('proposals', id, RecordDecision.approve),
      );
      expect(approved.status, 2);
      expect(approved.lockVersion, 5);
      final detail = _value(await repository.get('proposals', id));
      expect(detail.activity.first.note, 'Requote');
      expect(detail.abilities.approve, isFalse);
    },
  );

  test(
    'creates, edits, comments, lists options and deletes only in memory',
    () async {
      expect(
        await repository.create('deals', {'name': 'Invalid'}),
        _error<RecordDto, Validation>(),
      );
      final fresh = _value(
        await repository.create('deals', {
          'name': 'Ancillary work',
          'lead': 'lead-a',
          'amount': 180,
        }),
      );
      expect(fresh.id, matches(RegExp(r'^[0-7][0-9A-HJKMNP-TV-Z]{25}$')));
      final edited = _value(
        await repository.update('deals', fresh.id, {
          'amount': 245,
        }, lockVersion: 1),
      );
      expect(edited.number('amount'), 245);
      final comment = _value(
        await repository.addComment('deals', fresh.id, '  Accepted scope  '),
      );
      expect(comment.body, 'Accepted scope');
      expect(
        _value(await repository.get('deals', fresh.id)).comments!.single.body,
        comment.body,
      );
      expect(
        _value(await repository.options('deals', q: 'ancillary', limit: 1))
            .single
            .id,
        fresh.id,
      );
      expect(
        await repository.delete(
          'deals',
          fresh.id,
          lockVersion: edited.lockVersion,
        ),
        isA<Ok<void>>(),
      );
      expect(
        await repository.get('deals', fresh.id),
        _error<RecordDetail, NotFound>(),
      );
      expect(loads['deals'], 1);
    },
  );

  test(
    'computes own and all abilities and filters related records per role',
    () async {
      final lead = _value(await repository.get('leads', 'lead-a'));
      expect(
        lead.related
            .singleWhere((related) => related.entityKey == 'deals')
            .data,
        hasLength(2),
      );
      behavior.role = MockRole.salesManager;
      final sales = _value(await repository.get('deals', 'deal-a'));
      expect(sales.abilities.edit, isTrue);
      expect(
        _value(await repository.get('projects', 'project-a')).abilities.edit,
        isFalse,
      );

      behavior.role = MockRole.developer;
      expect(_value(await repository.list('tasks')).data.single.id, 'task-dev');
      expect(
        await repository.get('tasks', 'task-pm'),
        _error<RecordDetail, Forbidden>(),
      );
      expect(
        _value(await repository.get('tasks', 'task-dev')).abilities.edit,
        isTrue,
      );
      expect(
        _value(await repository.get('deals', 'deal-a')).abilities.transitions,
        isEmpty,
      );
      expect(
        await repository.decide(
          'proposals',
          'proposal-a',
          RecordDecision.approve,
        ),
        _error<RecordDto, Forbidden>(),
      );
    },
  );

  test('consumes one injected failure and surfaces offline mode', () async {
    behavior.failNext = true;
    expect(await repository.list('deals'), _error<RecordsPage, Server>());
    expect(loads, isEmpty);
    expect(await repository.list('deals'), isA<Ok<RecordsPage>>());
    behavior.offline = true;
    expect(
      await repository.get('deals', 'deal-a'),
      _error<RecordDetail, Offline>(),
    );
    behavior.offline = false;
    expect(
      await repository.get('missing', 'deal-a'),
      _error<RecordDetail, NotFound>(),
    );
  });

  test(
    'parallel updates with the same version permit exactly one saved write',
    () async {
      final results = await Future.wait([
        repository.update('deals', 'deal-a', {'amount': 600}, lockVersion: 1),
        repository.update('deals', 'deal-a', {'amount': 700}, lockVersion: 1),
      ]);
      expect(results.whereType<Ok<RecordDto>>(), hasLength(1));
      expect(
        results.whereType<Err<RecordDto>>().single.failure,
        isA<Conflict>(),
      );
      expect(
        _value(await repository.get('deals', 'deal-a')).data.lockVersion,
        2,
      );
    },
  );
}

T _value<T>(Result<T> result) {
  expect(result, isA<Ok<T>>());
  return (result as Ok<T>).value;
}

Matcher _error<T, F extends Failure>() =>
    isA<Err<T>>().having((result) => result.failure, 'failure', isA<F>());
