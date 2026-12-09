import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';

bool matchesRecord(
  EntityConfig entity,
  RecordDto row,
  RecordQuery query,
  MockSession actor,
) {
  if (!actor.allows(entity, RecordAction.view, row)) {
    return false;
  }
  if (query.mine && !actor.owns(entity, row)) {
    return false;
  }
  if (query.statuses.isNotEmpty && !query.statuses.contains(row.status)) {
    return false;
  }
  for (final filter in query.filters.entries) {
    final value = row[filter.key];
    final expected = filter.value;
    if (expected == '__null__' || expected == null) {
      if (value != null && value != '') {
        return false;
      }
    } else if (expected == 'me') {
      if (value != actor.employeeId) {
        return false;
      }
    } else if (value?.toString() != expected.toString()) {
      return false;
    }
  }
  if (query.from == null && query.to == null) {
    return true;
  }
  final date = row.date(entity.dateField);
  if (date == null) {
    return false;
  }
  final day = _dateOnly(date);
  final from = query.from;
  final to = query.to;
  return (from == null || !day.isBefore(_dateOnly(from))) &&
      (to == null || !day.isAfter(_dateOnly(to)));
}

bool matchesSearch(
  EntityConfig entity,
  RecordDto row,
  String query,
  RecordRefs refs,
) {
  final stage = entity.stage(row.status);
  final parts = <String>[
    row.name,
    row.code,
    if (stage != null) ...[stage.labelAr, stage.labelEn],
  ];
  for (final field in entity.fields) {
    final value = row.text(field.key);
    if (value == null) {
      continue;
    }
    if (field.type == FieldType.relation) {
      final reference = refs[field.entityKey]?[value];
      if (reference != null && !reference.deleted) parts.add(reference.name);
    } else {
      parts.add(value);
    }
  }
  final haystack = parts.join(' ').toLowerCase();
  return query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .every(haystack.contains);
}

int compareRecords(
  RecordDto a,
  RecordDto b,
  String sort,
  SortDirection direction,
) {
  final first = a[sort];
  final second = b[sort];
  if (first == null || second == null) {
    return first == second
        ? a.id.compareTo(b.id)
        : first == null
        ? 1
        : -1;
  }
  final order = first is num && second is num
      ? first.compareTo(second)
      : first.toString().toLowerCase().compareTo(
          second.toString().toLowerCase(),
        );
  if (order == 0) {
    return a.id.compareTo(b.id);
  }
  return direction == SortDirection.asc ? order : -order;
}

DateTime _dateOnly(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);
