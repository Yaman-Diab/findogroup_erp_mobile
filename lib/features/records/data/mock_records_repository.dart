import '../../../core/catalog/catalog.dart';
import '../../../core/catalog/catalog_repository.dart';
import '../../../core/errors/failure.dart';
import '../../../core/events/record_change_bus.dart';
import '../../../core/l10n/locale_holder.dart';
import '../../../core/mock/mock_config.dart';
import '../domain/records_models.dart';
import '../domain/records_repository.dart';
import 'mock_record_store.dart';

/// MOCK — implements the generic [RecordsRepository] over [MockRecordStore].
/// It plays the server's role (abilities, stage transitions, decisions,
/// messages in the active language); the UI only reads `abilities`.
/// Replace with a Dio-backed class — Cubits and widgets stay untouched.
class MockRecordsRepository implements RecordsRepository {
  MockRecordsRepository(
    this._catalogRepository,
    this._config,
    this._bus, {
    required this.meEmployeeId,
    required String Function() currentUserName,
    DateTime Function()? clock,
  })  : _currentUserName = currentUserName,
        _clock = clock;

  final CatalogRepository _catalogRepository;
  final MockConfig _config;
  final RecordChangeBus _bus;

  /// `user.employee.id` of the demo account.
  final String meEmployeeId;
  final String Function() _currentUserName;
  final DateTime Function()? _clock;

  late MockRecordStore _store;
  Future<void>? _ready;

  /// The store is built from the real catalog the first time it is needed.
  Future<void> _ensure() => _ready ??= () async {
        final catalog = await _catalogRepository.load();
        _store = MockRecordStore(
          catalog,
          meEmployeeId: meEmployeeId,
          clock: _clock,
        );
      }();

  Catalog get _catalog => _store.catalog;

  @override
  Future<RecordPage> list(
    String type, {
    String? query,
    List<int>? statuses,
    Map<String, int> filters = const {},
    int page = 1,
    int perPage = 20,
  }) async {
    await _config.delay();
    await _ensure();
    final entity = _entity(type);
    final q = query?.trim().toLowerCase() ?? '';

    final rows = _store.table(type).where((r) {
      if (statuses != null && !statuses.contains(r['status'])) return false;
      for (final f in filters.entries) {
        if (r[f.key] != f.value) return false;
      }
      if (q.isNotEmpty) {
        final name = '${r['name']}'.toLowerCase();
        final code = '${r['code']}'.toLowerCase();
        if (!name.contains(q) && !code.contains(q)) return false;
      }
      return true;
    }).toList();

    // Sort by due date when the entity has one (rows without it last);
    // otherwise most recently updated first — like the web lists.
    final hasDue = entity.field('due') != null;
    rows.sort((a, b) {
      if (hasDue) {
        final da = a['due'] as String?;
        final db = b['due'] as String?;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      }
      return (b['updated_at']! as String).compareTo(a['updated_at']! as String);
    });

    final lastPage = rows.isEmpty ? 1 : (rows.length / perPage).ceil();
    final from = (page - 1) * perPage;
    final slice = from >= rows.length
        ? <Map<String, Object?>>[]
        : rows.skip(from).take(perPage).toList();

    return RecordPage(
      items: [for (final r in slice) _record(type, r)],
      refs: _refsFor(entity, slice),
      meta: PageMeta(
        total: rows.length,
        page: page,
        perPage: perPage,
        lastPage: lastPage,
      ),
    );
  }

  @override
  Future<RecordDetail> detail(String type, String id) async {
    await _config.delay();
    await _ensure();
    return _detail(type, id);
  }

  @override
  Future<RecordDetail> transition(String type, String id, int status) async {
    await _config.delay();
    await _ensure();
    final entity = _entity(type);
    final row = _row(type, id);
    final allowed = _transitions(entity, row['status']! as int);
    if (entity.transitions == null || !allowed.contains(status)) {
      throw _validation(
        'status',
        LocaleHolder.isArabic
            ? 'لا يمكن نقل السجل إلى هذه المرحلة.'
            : 'This record cannot be moved to that stage.',
      );
    }
    _store.setStatus(type, id, status, _currentUserName());
    _bus.emit(type, id);
    return _detail(type, id);
  }

  @override
  Future<RecordDetail> decide(
    String type,
    String id, {
    required bool approve,
    String? note,
  }) async {
    await _config.delay();
    await _ensure();
    final entity = _entity(type);
    final row = _row(type, id);
    final approval = entity.approval;
    if (approval == null || row['status'] != approval.pending) {
      throw _validation(
        'action',
        LocaleHolder.isArabic
            ? 'هذا السجل ليس بانتظار قرار.'
            : 'This record is not waiting for a decision.',
      );
    }
    _store.setStatus(
      type,
      id,
      approve ? approval.approve : approval.reject,
      _currentUserName(),
      action: approve ? 'approved' : 'rejected',
      note: note,
    );
    _bus.emit(type, id);
    return _detail(type, id);
  }

  @override
  Future<RecordDetail> addComment(String type, String id, String body) async {
    await _config.delay();
    await _ensure();
    final entity = _entity(type);
    _row(type, id);
    final trimmed = body.trim();
    if (!entity.comments) {
      throw ForbiddenFailure(
        LocaleHolder.isArabic
            ? 'التعليقات غير مفعّلة لهذا النوع.'
            : 'Comments are not enabled for this type.',
      );
    }
    if (trimmed.isEmpty) {
      throw _validation(
        'body',
        LocaleHolder.isArabic
            ? 'نص التعليق مطلوب.'
            : 'The comment body is required.',
      );
    }
    _store.addComment(type, id, trimmed, _currentUserName());
    _bus.emit(type, id);
    return _detail(type, id);
  }

  // -------------------------------------------------------------- helpers

  EntityDef _entity(String type) {
    final e = _catalog.entity(type);
    if (e == null) throw _notFound();
    return e;
  }

  Map<String, Object?> _row(String type, String id) {
    final r = _store.find(type, id);
    if (r == null) throw _notFound();
    return r;
  }

  /// Moves a client may request from [status]: the entity's `transitions`
  /// row, minus approve targets (decisions only) and nothing while a
  /// decision is pending.
  List<int> _transitions(EntityDef e, int status) {
    final rows = e.transitions;
    if (rows == null || status < 0 || status >= rows.length) return const [];
    final approval = e.approval;
    if (approval != null && status == approval.pending) return const [];
    return [
      for (final t in rows[status])
        if (approval == null || t != approval.approve) t,
    ];
  }

  RecordDetail _detail(String type, String id) {
    final entity = _entity(type);
    final row = _row(type, id);
    final status = row['status']! as int;
    final approval = entity.approval;
    final frozen = entity.lockOnApproval &&
        approval != null &&
        status == approval.approve;

    return RecordDetail(
      record: _record(type, row),
      refs: _refsFor(entity, [row]),
      comments: [
        for (final c in _store.commentsOf(id))
          RecordComment(
            id: c['id']! as String,
            body: c['body']! as String,
            authorName: (c['user'] as Map?)?['name'] as String?,
            createdAt: DateTime.tryParse('${c['created_at']}'),
          ),
      ],
      activity: [
        for (final a in _store.activityOf(id))
          ActivityEntry(
            id: a['id']! as String,
            action: a['action']! as String,
            actor: a['actor'] as String?,
            at: DateTime.tryParse('${a['at']}'),
          ),
      ],
      abilities: RecordAbilities(
        edit: !entity.readonly && !frozen,
        delete: false,
        approve:
            !entity.readonly && approval != null && status == approval.pending,
        comment: entity.comments,
        transitions: entity.readonly ? const [] : _transitions(entity, status),
      ),
    );
  }

  ErpRecord _record(String type, Map<String, Object?> row) {
    const system = {
      'id',
      'code',
      'name',
      'status',
      'lock_version',
      'created_by',
      'created_at',
      'updated_at',
    };
    return ErpRecord(
      type: type,
      id: row['id']! as String,
      code: row['code']! as String,
      name: row['name']! as String,
      status: row['status']! as int,
      lockVersion: row['lock_version']! as int,
      createdAt: DateTime.tryParse('${row['created_at']}'),
      updatedAt: DateTime.tryParse('${row['updated_at']}'),
      values: {
        for (final e in row.entries)
          if (!system.contains(e.key)) e.key: e.value,
      },
    );
  }

  RefIndex _refsFor(EntityDef entity, List<Map<String, Object?>> rows) {
    final byEntity = <String, Map<String, RefBrief>>{};
    for (final f in entity.fields) {
      final target = f.ref;
      if (f.type != FieldType.ref || target == null) continue;
      for (final r in rows) {
        final id = r[f.key];
        if (id is! String) continue;
        final t = _store.find(target, id);
        if (t == null) continue;
        byEntity.putIfAbsent(target, () => {})[id] = RefBrief(
          id: id,
          code: t['code']! as String,
          name: t['name']! as String,
        );
      }
    }
    return RefIndex(byEntity);
  }

  ValidationFailure _validation(String field, String message) =>
      ValidationFailure(message, errors: {field: [message]});

  NotFoundFailure _notFound() => NotFoundFailure(
        LocaleHolder.isArabic ? 'السجل غير موجود.' : 'Record not found.',
      );
}
