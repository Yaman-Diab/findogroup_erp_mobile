import 'package:equatable/equatable.dart';

/// A bilingual label `{ "ar": …, "en": … }` — catalog labels are data
/// delivered by the API (CATALOG_ANALYSIS.md §7), never app strings.
class Label extends Equatable {
  const Label({required this.ar, required this.en});

  final String ar;
  final String en;

  String of(String lang) => lang == 'ar' ? ar : en;

  factory Label.fromJson(Object? json) {
    if (json is Map) {
      return Label(
        ar: (json['ar'] ?? json['en'] ?? '') as String,
        en: (json['en'] ?? json['ar'] ?? '') as String,
      );
    }
    final s = '$json';
    return Label(ar: s, en: s);
  }

  @override
  List<Object?> get props => [ar, en];
}

/// Field types of the catalog (DATA_MODELS.md §3). Unknown types degrade to
/// [text] so a catalog change never crashes an older app.
enum FieldType {
  text,
  textarea,
  email,
  phone,
  url,
  number,
  money,
  percent,
  rating,
  boolean,
  date,
  time,
  datetime,
  enumeration,
  ref,
  role,
  file,
  files,
  items;

  static FieldType parse(String? raw) => switch (raw) {
        'text' => text,
        'textarea' => textarea,
        'email' => email,
        'phone' => phone,
        'url' => url,
        'number' => number,
        'money' => money,
        'percent' => percent,
        'rating' => rating,
        'boolean' => boolean,
        'date' => date,
        'time' => time,
        'datetime' => datetime,
        'enum' => enumeration,
        'ref' => ref,
        'role' => role,
        'file' => file,
        'files' => files,
        'items' => items,
        _ => text,
      };
}

class FieldDef extends Equatable {
  const FieldDef({
    required this.key,
    required this.label,
    required this.type,
    this.ref,
    this.enumSet,
  });

  final String key;
  final Label label;
  final FieldType type;

  /// Target entity key of a `ref` field.
  final String? ref;

  /// Stage-set key of an `enum` field.
  final String? enumSet;

  factory FieldDef.fromJson(Map<String, Object?> json) => FieldDef(
        key: json['key']! as String,
        label: Label.fromJson(json['label']),
        type: FieldType.parse(json['type'] as String?),
        ref: json['ref'] as String?,
        enumSet: json['enum'] as String?,
      );

  @override
  List<Object?> get props => [key, label, type, ref, enumSet];
}

/// `approval: { pending, approve, reject }` — three stage indexes.
class ApprovalDef extends Equatable {
  const ApprovalDef({
    required this.pending,
    required this.approve,
    required this.reject,
  });

  final int pending;
  final int approve;
  final int reject;

  @override
  List<Object?> get props => [pending, approve, reject];
}

class EntityDef extends Equatable {
  const EntityDef({
    required this.key,
    required this.label,
    required this.module,
    required this.prefix,
    required this.statusSet,
    required this.required,
    required this.columns,
    required this.fields,
    this.approval,
    this.transitions,
    this.comments = false,
    this.lockOnApproval = false,
    this.readonly = false,
    this.requesterApproves = false,
  });

  final String key;
  final Label label;
  final String module;
  final String prefix;

  /// Stage-set key of the `status` column.
  final String statusSet;
  final List<String> required;
  final List<String> columns;
  final List<FieldDef> fields;
  final ApprovalDef? approval;

  /// `transitions[from] = [to…]`; null when the entity allows free status.
  final List<List<int>>? transitions;
  final bool comments;
  final bool lockOnApproval;
  final bool readonly;
  final bool requesterApproves;

  FieldDef? field(String key) {
    for (final f in fields) {
      if (f.key == key) return f;
    }
    return null;
  }

  factory EntityDef.fromJson(String key, Map<String, Object?> json) {
    List<String> strings(Object? v) =>
        [for (final s in (v as List? ?? const [])) '$s'];

    final approval = json['approval'];
    final transitions = json['transitions'];
    return EntityDef(
      key: key,
      label: Label.fromJson(json['label']),
      module: json['module']! as String,
      prefix: json['prefix']! as String,
      statusSet: json['status']! as String,
      required: strings(json['required']),
      columns: strings(json['columns']),
      fields: [
        for (final f in (json['fields'] as List? ?? const []))
          FieldDef.fromJson((f as Map).cast<String, Object?>()),
      ],
      approval: approval is Map
          ? ApprovalDef(
              pending: approval['pending']! as int,
              approve: approval['approve']! as int,
              reject: approval['reject']! as int,
            )
          : null,
      transitions: transitions is List
          ? [
              for (final row in transitions)
                [for (final t in (row as List)) t as int],
            ]
          : null,
      comments: json['comments'] == true,
      lockOnApproval: json['lockOnApproval'] == true,
      readonly: json['readonly'] == true,
      requesterApproves: json['requesterApproves'] == true,
    );
  }

  @override
  List<Object?> get props => [key, module, prefix, statusSet, fields];
}

class PageDef extends Equatable {
  const PageDef({
    required this.key,
    required this.label,
    required this.kind,
    this.requires,
  });

  final String key;
  final Label label;

  /// Renderer kind: an entity key, `board:<type>`, `dash`, `calendar`, …
  final String kind;
  final String? requires;

  factory PageDef.fromJson(Map<String, Object?> json) => PageDef(
        key: json['key']! as String,
        label: Label.fromJson(json['label']),
        kind: json['kind']! as String,
        requires: json['requires'] as String?,
      );

  @override
  List<Object?> get props => [key, kind, requires];
}

class ModuleDef extends Equatable {
  const ModuleDef({
    required this.key,
    required this.label,
    required this.pages,
  });

  final String key;
  final Label label;
  final List<PageDef> pages;

  factory ModuleDef.fromJson(Map<String, Object?> json) => ModuleDef(
        key: json['key']! as String,
        label: Label.fromJson(json['label']),
        pages: [
          for (final p in (json['pages'] as List? ?? const []))
            PageDef.fromJson((p as Map).cast<String, Object?>()),
        ],
      );

  @override
  List<Object?> get props => [key, pages];
}

/// Typed, immutable view of `GET /catalog`. The app never hand-writes a class
/// per entity: records are generic and this describes how to show them.
class Catalog extends Equatable {
  const Catalog({
    required this.currency,
    required this.modules,
    required this.stages,
    required this.entities,
  });

  final String currency;
  final List<ModuleDef> modules;
  final Map<String, List<Label>> stages;
  final Map<String, EntityDef> entities;

  EntityDef? entity(String key) => entities[key];

  ModuleDef? module(String key) {
    for (final m in modules) {
      if (m.key == key) return m;
    }
    return null;
  }

  PageDef? page(String module, String page) {
    final m = this.module(module);
    if (m == null) return null;
    for (final p in m.pages) {
      if (p.key == page) return p;
    }
    return null;
  }

  /// Label of stage [index] in [set]; the index itself if unknown. Stage
  /// numbers are data — never hard-code their meaning.
  String stageLabel(String set, int index, String lang) {
    final list = stages[set];
    if (list == null || index < 0 || index >= list.length) return '$index';
    return list[index].of(lang);
  }

  int stageCount(String set) => stages[set]?.length ?? 0;

  factory Catalog.fromJson(Map<String, Object?> json) {
    final stages = <String, List<Label>>{};
    (json['stages'] as Map? ?? const {}).forEach((k, v) {
      stages['$k'] = [for (final l in (v as List)) Label.fromJson(l)];
    });
    final entities = <String, EntityDef>{};
    (json['entities'] as Map? ?? const {}).forEach((k, v) {
      entities['$k'] = EntityDef.fromJson(
        '$k',
        (v as Map).cast<String, Object?>(),
      );
    });
    return Catalog(
      currency: (json['currency'] as String?) ?? 'EGP',
      modules: [
        for (final m in (json['modules'] as List? ?? const []))
          ModuleDef.fromJson((m as Map).cast<String, Object?>()),
      ],
      stages: stages,
      entities: entities,
    );
  }

  @override
  List<Object?> get props => [currency, modules, stages, entities];
}
