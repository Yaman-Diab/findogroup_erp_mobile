import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';

final formTestClock = FixedClock.mock();
final formTestFixtures = {
  'leads': [
    RecordDto({
      'id': 'lead-a',
      'name': 'Atlas opportunity',
      'code': 'LD-0001',
      'owner': MockSession.pmId,
      'channel': 1,
      'email': 'atlas@example.invalid',
      'phone': '+20 10 0000 0001',
      'due': '2026-12-11',
      'status': 0,
      'lock_version': 1,
      'notes': 'Kickoff confirmed',
    }),
  ],
  'deals': [
    RecordDto({
      'id': 'deal-a',
      'name': 'Atlas retainer',
      'code': 'DL-0001',
      'lead': 'lead-a',
      'client': 'client-a',
      'owner': MockSession.pmId,
      'amount': 12000,
      'probability': 40,
      'due': '2026-12-20',
      'status': 0,
      'lock_version': 1,
    }),
  ],
  'employees': [
    RecordDto({
      'id': MockSession.pmId,
      'name': 'Mariam Hassan',
      'code': 'EMP-01',
    }),
  ],
  'clients': [
    RecordDto({'id': 'client-a', 'name': 'Atlas studio', 'code': 'CL-01'}),
  ],
  'proposals': [
    RecordDto({
      'id': 'proposal-a',
      'name': 'Retainer proposal',
      'code': 'PRP-1',
      'client': 'client-a',
      'deal': 'deal-a',
      'due': '2026-12-11',
      'status': 0,
      'lock_version': 1,
      'items': [
        {'name': 'Design', 'qty': 2, 'price': 700},
      ],
      'notes': 'Draft scope',
    }),
  ],
};

FakeRecordsRepository formTestRepository({MockBehavior? behavior}) {
  return FakeRecordsRepository(
    registry: defaultEntityRegistry,
    load: (key) async => formTestFixtures[key] ?? [],
    clock: formTestClock,
    behavior: behavior ?? MockBehavior(latency: Duration.zero),
  );
}
