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
}
