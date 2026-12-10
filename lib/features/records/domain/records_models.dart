import 'package:equatable/equatable.dart';

/// `{ total, page, per_page, last_page }`.
class PageMeta extends Equatable {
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

  bool get hasMore => page < lastPage;

  @override
  List<Object?> get props => [total, page, perPage, lastPage];
}

/// One entry of the response's `refs` index:
/// `refs[<entity>][<id>] = { id, code, name, status, deleted }`.
class RefBrief extends Equatable {
  const RefBrief({
    required this.id,
    required this.code,
    required this.name,
    this.deleted = false,
  });

  final String id;
  final String code;
  final String name;
  final bool deleted;

  @override
  List<Object?> get props => [id, code, name, deleted];
}

/// Names of related records, so a `ref` field shows a label without extra
/// calls (DATA_MODELS.md §4.1).
class RefIndex extends Equatable {
  const RefIndex([this._byEntity = const {}]);

  final Map<String, Map<String, RefBrief>> _byEntity;

  RefBrief? lookup(String entity, Object? id) {
    if (id is! String) return null;
    return _byEntity[entity]?[id];
  }

  RefIndex merge(RefIndex other) {
    final merged = <String, Map<String, RefBrief>>{
      for (final e in _byEntity.entries) e.key: {...e.value},
    };
    other._byEntity.forEach((entity, rows) {
      merged.putIfAbsent(entity, () => {}).addAll(rows);
    });
    return RefIndex(merged);
  }

  @override
  List<Object?> get props => [_byEntity];
}

/// One generic record: the typed system columns plus a bag of catalog
/// fields (DATA_MODELS.md §4–§5). The catalog's `FieldDef` drives how each
/// value is read and shown; there is no class per entity.
class ErpRecord extends Equatable {
  const ErpRecord({
    required this.type,
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    required this.values,
    required this.lockVersion,
    this.createdAt,
    this.updatedAt,
  });

  final String type;
  final String id;
  final String code;
  final String name;

  /// Index into the entity's stage set.
  final int status;

  /// Catalog fields by key, wire-typed (`String`, `num`, `bool`, `List`, …).
  final Map<String, Object?> values;
  final int lockVersion;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Object? operator [](String key) => values[key];

  @override
  List<Object?> get props => [
        type,
        id,
        code,
        name,
        status,
        values,
        lockVersion,
        createdAt,
        updatedAt,
      ];
}

class RecordPage extends Equatable {
  const RecordPage({
    required this.items,
    required this.refs,
    required this.meta,
  });

  final List<ErpRecord> items;
  final RefIndex refs;
  final PageMeta meta;

  @override
  List<Object?> get props => [items, refs, meta];
}

class RecordComment extends Equatable {
  const RecordComment({
    required this.id,
    required this.body,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String body;
  final String? authorName;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, body, authorName, createdAt];
}

class ActivityEntry extends Equatable {
  const ActivityEntry({
    required this.id,
    required this.action,
    required this.actor,
    required this.at,
  });

  final String id;
  final String action;
  final String? actor;
  final DateTime? at;

  @override
  List<Object?> get props => [id, action, actor, at];
}

/// `abilities` — the only source of truth for which buttons exist. The app
/// shows what the server allows and never decides this itself.
class RecordAbilities extends Equatable {
  const RecordAbilities({
    required this.edit,
    required this.delete,
    required this.approve,
    required this.comment,
    required this.transitions,
  });

  final bool edit;
  final bool delete;
  final bool approve;
  final bool comment;

  /// Target stage indexes the account may move this record to.
  final List<int> transitions;

  @override
  List<Object?> get props => [edit, delete, approve, comment, transitions];
}

/// `GET /records/{type}/{id}`.
class RecordDetail extends Equatable {
  const RecordDetail({
    required this.record,
    required this.refs,
    required this.comments,
    required this.activity,
    required this.abilities,
  });

  final ErpRecord record;
  final RefIndex refs;
  final List<RecordComment> comments;
  final List<ActivityEntry> activity;
  final RecordAbilities abilities;

  @override
  List<Object?> get props => [record, refs, comments, activity, abilities];
}
