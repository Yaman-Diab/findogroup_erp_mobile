import 'dart:convert';

import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/data/record_asset_source.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'every bundled record asset can be queried through the repository',
    () async {
      final repository = FakeRecordsRepository(
        registry: defaultEntityRegistry,
        load: RecordAssetSource(rootBundle).load,
        clock: FixedClock.mock(),
        behavior: MockBehavior(latency: Duration.zero),
      );

      for (final config in defaultEntityRegistry.entities) {
        final result = await repository.list(config.key);
        expect(result, isA<Ok<RecordsPage>>(), reason: config.key);
        final page = (result as Ok<RecordsPage>).value;
        expect(page.meta.page, 1, reason: config.key);
        expect(page.meta.total, greaterThan(0), reason: config.key);
        expect(page.data, isNotEmpty, reason: config.key);
      }

      final session = jsonDecode(
        await rootBundle.loadString('assets/mock/session.json'),
      ) as Map<String, Object?>;
      final personas = session['personas']! as List<Object?>;
      expect(
        personas.cast<Map<String, Object?>>().map(
          (persona) => persona['employee_id'],
        ),
        unorderedEquals([
          MockSession.pmId,
          MockSession.salesManagerId,
          MockSession.developerId,
        ]),
      );
    },
  );
}
