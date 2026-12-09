import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';

typedef RecordRefs = Map<String, Map<String, RecordRef>>;

final class RecordRef {
  const RecordRef({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    this.deleted = false,
  });

  factory RecordRef.fromRecord(RecordDto record) => RecordRef(
    id: record.id,
    code: record.code,
    name: record.name,
    status: record.status,
  );

  final String id;
  final String code;
  final String name;
  final int status;
  final bool deleted;
}

final class PageMeta {
  const PageMeta({
    required this.total,
    required this.page,
    required this.perPage,
    required this.lastPage,
  });

  final int total;
  final int page;
  final int perPage;
  final int lastPage;
}

final class RecordsPage {
  const RecordsPage({
    required this.data,
    required this.refs,
    required this.meta,
    this.canCreate = false,
  });

  final List<RecordDto> data;
  final RecordRefs refs;
  final PageMeta meta;
  final bool canCreate;
}

final class RelatedRecords {
  const RelatedRecords(this.entityKey, this.data);

  final String entityKey;
  final List<RecordDto> data;
}

final class RecordComment {
  const RecordComment({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String body;
  final DateTime createdAt;
}

enum ActivityAction {
  created,
  updated,
  transitioned,
  approved,
  rejected,
  commented,
}

final class RecordActivity {
  const RecordActivity({
    required this.action,
    required this.authorId,
    required this.createdAt,
    this.fromStatus,
    this.toStatus,
    this.note,
  });

  final ActivityAction action;
  final String authorId;
  final DateTime createdAt;
  final int? fromStatus;
  final int? toStatus;
  final String? note;
}

final class RecordDetail {
  const RecordDetail({
    required this.data,
    required this.refs,
    required this.abilities,
    this.related = const [],
    this.comments = const [],
    this.activity = const [],
    this.warnings = const [],
  });

  final RecordDto data;
  final RecordRefs refs;
  final Abilities abilities;
  final List<RelatedRecords> related;
  final List<RecordComment>? comments;
  final List<RecordActivity> activity;
  final List<String> warnings;
}
