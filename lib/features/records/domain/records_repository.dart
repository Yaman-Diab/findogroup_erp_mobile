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
}
