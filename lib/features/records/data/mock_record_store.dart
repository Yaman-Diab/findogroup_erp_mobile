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
  }
}
