<<<<<<< HEAD
import 'dart:async';

import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/data/record_asset_source.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';

final class RecordCollection {
  RecordCollection(List<RecordDto> rows)
    : records = {for (final row in rows) row.id: row} {
    if (records.length != rows.length || records.containsKey('')) {
      throw const FormatException(
        'Mock record ids must be unique and nonempty',
      );
    }
  }

  final Map<String, RecordDto> records;
  final comments = <String, List<RecordComment>>{};
  final activity = <String, List<RecordActivity>>{};
}

final class MockRecordStore {
  MockRecordStore(this.registry, this.loadRows);

  final EntityRegistry registry;
  final RecordLoader loadRows;
  final _loaded = <String, Future<RecordCollection>>{};
  var _sequence = 0;
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  Future<RecordCollection> collection(String entityKey) async {
    final pending = _loaded.putIfAbsent(
      entityKey,
      () async => RecordCollection(await loadRows(entityKey)),
    );
    try {
      return await pending;
    } on Exception {
      if (identical(_loaded[entityKey], pending)) {
        unawaited(_loaded.remove(entityKey));
      }
      rethrow;
    }
  }

  String nextId(DateTime instant) {
    final timestamp = _encode(instant.millisecondsSinceEpoch, 10);
    final suffix = _encode(++_sequence, 14);
    return '${timestamp}ZZ$suffix';
  }

  String _encode(int number, int length) {
    final chars = List<int>.filled(length, _alphabet.codeUnitAt(0));
    var remainder = number;
    for (var index = length - 1; index >= 0 && remainder > 0; index--) {
      chars[index] = _alphabet.codeUnitAt(remainder % 32);
      remainder ~/= 32;
    }
    return String.fromCharCodes(chars);
  }

  Future<RecordRefs> refs(
    EntityConfig entity,
    Iterable<RecordDto> rows,
    MockSession actor,
  ) async {
    final references = <String, Set<String>>{};
    for (final row in rows) {
      for (final field in entity.fields.where(
        (field) => field.type == FieldType.relation,
      )) {
        final id = row.text(field.key);
        if (id != null && id.isNotEmpty) {
          references.putIfAbsent(field.entityKey!, () => <String>{}).add(id);
        }
      }
      final author = row.text('created_by');
      if (author != null && author.isNotEmpty) {
        references.putIfAbsent('employees', () => <String>{}).add(author);
      }
    }

    final result = <String, Map<String, RecordRef>>{};
    for (final entry in references.entries) {
      final related = registry[entry.key];
      if (related == null ||
          actor.scope(entry.key, RecordAction.view) == null) {
        continue;
      }
      final records = (await collection(entry.key)).records;
      final visible = <String, RecordRef>{};
      for (final id in entry.value) {
        final row = records[id];
        if (row == null) {
          visible[id] = RecordRef(
            id: id,
            code: '',
            name: '',
            status: 0,
            deleted: true,
          );
        } else if (actor.allows(related, RecordAction.view, row)) {
          visible[id] = RecordRef.fromRecord(row);
        }
      }
      result[entry.key] = Map.unmodifiable(visible);
    }
    return Map.unmodifiable(result);
  }

  Future<List<RelatedRecords>> children(
    EntityConfig entity,
    String id,
    MockSession actor,
  ) async {
    final groups = <RelatedRecords>[];
    for (final key in entity.relatedEntities) {
      final related = registry[key];
      if (related == null || actor.scope(key, RecordAction.view) == null) {
        continue;
      }
      final relations = related.fields.where(
        (field) => field.entityKey == entity.key,
      );
      if (relations.isEmpty) {
        continue;
      }
      final records = (await collection(key)).records.values;
      final visibleChildren = records
          .where((record) {
            return relations.any((field) => record.text(field.key) == id) &&
                actor.allows(related, RecordAction.view, record);
          })
          .toList(growable: false);
      if (visibleChildren.isNotEmpty) {
        groups.add(RelatedRecords(key, List.unmodifiable(visibleChildren)));
      }
    }
    return List.unmodifiable(groups);
=======
import 'dart:math';

import '../../../core/catalog/catalog.dart';
import 'mock_name_pools.dart';

/// MOCK — an in-memory "database" generated **from the real catalog**, so
/// every entity in scope has rows whose fields match its `FieldDef`s exactly
/// (types, refs, enums). Records are kept in the wire shape of
/// `GET /records/{type}` (DATA_MODELS.md §4). Deterministic: the same catalog
/// always yields the same rows. Replace its consumers with Dio calls later.
class MockRecordStore {
  MockRecordStore(
    this.catalog, {
    required this.meEmployeeId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Catalog catalog;

  /// `user.employee.id` — the demo account, first row of `employees`.
  final String meEmployeeId;
  final DateTime Function() _clock;

  final Map<String, List<Map<String, Object?>>> _tables = {};
  final Set<String> _generating = {};
  final Map<String, List<Map<String, Object?>>> _comments = {};
  final Map<String, List<Map<String, Object?>>> _activity = {};
  int _seq = 0;

  DateTime get now => _clock();

  /// All rows of [type] (generated on first access).
  List<Map<String, Object?>> table(String type) =>
      _tables[type] ??= _generate(type);

  Map<String, Object?>? find(String type, String id) {
    for (final r in table(type)) {
      if (r['id'] == id) return r;
    }
    return null;
  }

  List<Map<String, Object?>> commentsOf(String id) =>
      List.of(_comments[id] ?? const []);

  List<Map<String, Object?>> activityOf(String id) =>
      List.of(_activity[id] ?? const []);

  void setStatus(
    String type,
    String id,
    int status,
    String actor, {
    String action = 'status',
    String? note,
  }) {
    final r = find(type, id)!;
    final from = r['status'];
    r['status'] = status;
    r['lock_version'] = (r['lock_version']! as int) + 1;
    r['updated_at'] = now.toIso8601String();
    _log(id, action, actor, {
      'status': [from, status],
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  void addComment(String type, String id, String body, String authorName) {
    _comments.putIfAbsent(id, () => []).insert(0, {
      'id': _nextId('cmt'),
      'body': body,
      'user': {'id': 'mock-user', 'name': authorName},
      'created_at': now.toIso8601String(),
    });
    find(type, id)!['updated_at'] = now.toIso8601String();
    _log(id, 'comment', authorName, const {});
  }

  // Padded before the number, so ids 1 and 10 stay different.
  String _nextId(String prefix) =>
      '$prefix${'${++_seq}'.padLeft(26 - prefix.length, '0')}';

  void _log(String id, String action, String actor, Map<String, Object?> ch) {
    _activity.putIfAbsent(id, () => []).insert(0, {
      'id': _nextId('act'),
      'action': action,
      'actor': actor,
      'at': now.toIso8601String(),
      'changes': ch,
    });
  }

  // ---------------------------------------------------------- generation

  List<Map<String, Object?>> _generate(String type) {
    final entity = catalog.entity(type);
    if (entity == null) return [];
    _generating.add(type);
    try {
      final names = mockNamePools[type];
      final count = names?.length ?? 5;
      final rng = Random(type.hashCode & 0x7fffffff);
      final rows = <Map<String, Object?>>[];
      for (var n = 0; n < count; n++) {
        rows.add(_row(entity, n, names, rng));
      }
      return rows;
    } finally {
      _generating.remove(type);
    }
  }

  String _id(String type, int n) {
    final k = type.toUpperCase().padRight(8, 'X').substring(0, 8);
    return '01JDMOCK$k${n.toString().padLeft(10, '0')}';
  }

  Map<String, Object?> _row(
    EntityDef e,
    int n,
    List<String>? names,
    Random rng,
  ) {
    final statusCount = max(1, catalog.stageCount(e.statusSet));
    final stamp = now.subtract(Duration(minutes: 25 + n * 140));
    final id = e.key == 'employees' && n == 0 ? meEmployeeId : _id(e.key, n);

    final row = <String, Object?>{
      'id': id,
      'code': '${e.prefix}-${(40 + n + 1).toString().padLeft(5, '0')}',
      'name': names != null ? names[n] : '${e.label.ar} ${n + 1}',
      'status': (n * 2 + (n ~/ 3)) % statusCount,
    };
    for (final f in e.fields) {
      row[f.key] = _value(e, f, n, rng);
    }
    row['lock_version'] = 1;
    row['created_by'] = 'mock-user';
    row['created_at'] =
        stamp.subtract(const Duration(days: 6)).toIso8601String();
    row['updated_at'] = stamp.toIso8601String();

    _activity[id] = [
      {
        'id': _nextId('act'),
        'action': 'created',
        'actor': 'منى عبد الله',
        'at': stamp.subtract(const Duration(days: 6)).toIso8601String(),
        'changes': const <String, Object?>{},
      },
    ];
    if (e.comments && n < 2) {
      _comments[id] = [
        {
          'id': _nextId('cmt'),
          'body': mockNotes[(n + 1) % mockNotes.length],
          'user': {'id': 'mock-user-2', 'name': 'منى عبد الله'},
          'created_at':
              stamp.add(const Duration(minutes: 30)).toIso8601String(),
        },
      ];
    }
    return row;
  }

  String _date(int offsetDays) {
    final d = now.add(Duration(days: offsetDays));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  String _dateTime(Duration offset) {
    final d = now.add(offset);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}T'
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  Object? _value(EntityDef e, FieldDef f, int n, Random rng) {
    switch (f.type) {
      case FieldType.ref:
        return _refId(e, f, n);
      case FieldType.enumeration:
        final count = max(1, catalog.stageCount(f.enumSet ?? ''));
        return (n + f.key.length) % count;
      case FieldType.date:
        return switch (f.key) {
          'due' => _date(n == 0 ? -2 : (n * 2) - 1),
          'end' => _date(20 + n * 5),
          _ => _date(-(6 + n * 3)),
        };
      case FieldType.datetime:
        return switch (f.key) {
          'publish_at' => _dateTime(Duration(days: n + 1, hours: 3)),
          'timestamp' => _dateTime(Duration(hours: -(n * 7 + 2))),
          _ => _dateTime(Duration(days: -(n * 2 + 1))),
        };
      case FieldType.time:
        return '${(9 + n % 8).toString().padLeft(2, '0')}:00';
      case FieldType.money:
        return switch (f.key) {
          'daily' => 400.0 + n * 150,
          'target' => 700.0 + n * 150,
          'spend' => 2300.0 + n * 910,
          _ => 4500.0 + n * 3200,
        };
      case FieldType.number:
        return switch (f.key) {
          'reach' => 4200 + n * 1830,
          'views' => 6100 + n * 2410,
          'likes' => 310 + n * 97,
          'comments' => 18 + n * 7,
          'shares' => 9 + n * 4,
          'saves' => 22 + n * 5,
          'hours' => [4, 8, 24, 48][n % 4],
          'response' => [1, 2, 4, 8][n % 4],
          'leaveBalance' => 21,
          _ => 1 + n * 2,
        };
      case FieldType.percent:
        return switch (f.key) {
          'engagement' => 2.5 + n * 0.8,
          _ => (20 + n * 15) % 100,
        };
      case FieldType.rating:
        return 1 + (n + 2) % 5;
      case FieldType.boolean:
        return n.isEven;
      case FieldType.email:
        return 'contact${n + 1}@example.com';
      case FieldType.phone:
        return '+20 100 000 0${(n + 10).toString().padLeft(3, '0')}';
      case FieldType.url:
        return 'https://example.com/${e.key}/${n + 1}';
      case FieldType.role:
        return 'developer';
      case FieldType.file:
        return null;
      case FieldType.files:
      case FieldType.items:
        return <Object?>[];
      case FieldType.textarea:
        return mockNotes[(n + f.key.length) % mockNotes.length];
      case FieldType.text:
        final pool = mockTextByKey[f.key];
        if (pool != null) return pool[n % pool.length];
        return switch (f.key) {
          'version' => 'v1.${4 + n}.0',
          'external' => 'EXT-${1000 + n}',
          _ => 'قيمة ${n + 1}',
        };
    }
  }

  String? _refId(EntityDef e, FieldDef f, int n) {
    final target = f.ref;
    if (target == null) return null;
    // A cycle (a → b → a, or a self-reference): leave it empty, which the
    // real API also does for an unset optional relation.
    if (_generating.contains(target)) return null;
    final rows = table(target);
    if (rows.isEmpty) return null;
    // "Me" owns a good share of the rows so "mine" lists are not empty.
    if (target == 'employees' && f.key == 'owner' && n.isEven) {
      return meEmployeeId;
    }
    return rows[(n + f.key.length) % rows.length]['id']! as String;
>>>>>>> d3d5d5fbdddd0a6721ec99cf41a74357416607d5
  }
}
