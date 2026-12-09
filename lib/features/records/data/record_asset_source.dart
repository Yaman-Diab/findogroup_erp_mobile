import 'package:findo_erp/core/data/fake_data_source.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:flutter/foundation.dart';

typedef RecordLoader = Future<List<RecordDto>> Function(String entityKey);

final class RecordAssetSource extends FakeDataSource {
  const RecordAssetSource(super.bundle);

  Future<List<RecordDto>> load(String entityKey) async {
    final Map<String, Object?> json;
    try {
      json = await readObject('$entityKey.json');
    } on FlutterError catch (error) {
      throw FormatException('Mock records could not be loaded', error);
    }
    final rows = json['data'];
    if (rows is! List<Object?>) {
      throw FormatException('Expected a data array for $entityKey');
    }

    return [for (final row in rows) _parseRow(row, entityKey)];
  }

  RecordDto _parseRow(Object? row, String entityKey) {
    if (row is! Map<String, Object?>) {
      throw FormatException('Expected a record object for $entityKey');
    }
    final record = RecordDto(row);
    if (record.id.isEmpty) {
      throw FormatException('A $entityKey record lacks an id');
    }
    return record;
  }
}
