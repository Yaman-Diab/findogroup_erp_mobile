import 'package:findo_erp/core/data/fake_data_source.dart';

final class ExampleFakeDataSource extends FakeDataSource {
  const ExampleFakeDataSource(super.bundle);

  Future<Map<String, Object?>> load() => readObject('example.json');
}
