import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';

final detailTestClock = FixedClock.mock();
final detailTestFixtures = {
  'leads': [
    RecordDto({
      'id': 'lead-a',
      'name': 'Atlas opportunity',
      'code': 'LD-0001',
      'owner': MockSession.pmId,
      'due': '2026-12-11',
      'status': 0,
      'lock_version': 1,
      'channel': 1,
      'notes': 'Kickoff confirmed',
    }),
  ],
  'employees': [
    RecordDto({'id': MockSession.pmId, 'name': 'مريم حسن', 'code': 'EMP-01'}),
  ],
  'proposals': [
    RecordDto({
      'id': 'proposal-a',
      'name': 'Retainer proposal',
      'code': 'PRP-1',
      'client': 'client-a',
      'due': '2026-12-11',
      'status': 1,
      'lock_version': 1,
      'items': [
        {'name': 'Design', 'qty': 2, 'price': 700},
      ],
    }),
  ],
  'clients': [
    RecordDto({'id': 'client-a', 'name': 'Atlas studio', 'code': 'CL-01'}),
  ],
  'tasks': [
    RecordDto({
      'id': 'task-a',
      'name': 'Review release',
      'code': 'TSK-0001',
      'owner': MockSession.pmId,
      'status': 0,
      'lock_version': 1,
      'project': 'project-a',
    }),
  ],
  'projects': [
    RecordDto({'id': 'project-a', 'name': 'Core update', 'code': 'PRJ-1'}),
  ],
};

FakeRecordsRepository detailTestRepository({MockBehavior? behavior}) {
  return FakeRecordsRepository(
    registry: defaultEntityRegistry,
    load: (key) async => detailTestFixtures[key] ?? [],
    clock: detailTestClock,
    behavior: behavior ?? MockBehavior(latency: Duration.zero),
  );
}
