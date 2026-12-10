<<<<<<< HEAD
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';

enum RecordDecision { approve, reject }

abstract interface class RecordsRepository {
  Future<Result<RecordsPage>> list(
    String entityKey, [
    RecordQuery query = const RecordQuery(),
  ]);
  Future<Result<RecordDetail>> get(String entityKey, String id);
  Future<Result<RecordDto>> create(
    String entityKey,
    Map<String, Object?> fields,
  );
  Future<Result<RecordDto>> update(
    String entityKey,
    String id,
    Map<String, Object?> fields, {
    required int lockVersion,
  });
  Future<Result<void>> delete(String entityKey, String id, {int? lockVersion});
  Future<Result<RecordDto>> transition(
    String entityKey,
    String id,
    int status, {
    int? lockVersion,
  });
  Future<Result<RecordDto>> decide(
    String entityKey,
    String id,
    RecordDecision decision, {
    String? note,
    int? lockVersion,
  });
  Future<Result<RecordComment>> addComment(
    String entityKey,
    String id,
    String body,
  );
  Future<Result<List<RecordRef>>> options(
    String entityKey, {
    String q = '',
    int limit = 50,
  });
=======
import 'records_models.dart';

/// The generic records API (`/records/{type}`) — one repository for every
/// entity, generic over `type` (FLUTTER_ARCHITECTURE.md §5.1). The mock and
/// the future Dio implementation both satisfy it.
abstract class RecordsRepository {
  /// `GET /records/{type}?q=&status=1,2&filter[key]=n&page=&per_page=`.
  /// [statuses] are stage indexes; null = all. [filters] match enum fields.
  Future<RecordPage> list(
    String type, {
    String? query,
    List<int>? statuses,
    Map<String, int> filters = const {},
    int page = 1,
    int perPage = 20,
  });

  Future<RecordDetail> detail(String type, String id);

  /// `POST …/transition { status }` — only entities with `transitions`.
  Future<RecordDetail> transition(String type, String id, int status);

  /// `POST …/decision { decision, note }` — approve or reject.
  Future<RecordDetail> decide(
    String type,
    String id, {
    required bool approve,
    String? note,
  });

  /// `POST …/comments { body }`.
  Future<RecordDetail> addComment(String type, String id, String body);
>>>>>>> d3d5d5fbdddd0a6721ec99cf41a74357416607d5
}
