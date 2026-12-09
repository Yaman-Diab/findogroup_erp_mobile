import 'package:bloc_test/bloc_test.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_detail_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/record_detail_fixtures.dart';

void main() {
  final leads = defaultEntityRegistry['leads']!;
  late FakeRecordsRepository repository;

  setUp(() => repository = detailTestRepository());

  blocTest<RecordDetailCubit, RecordDetailState>(
    'loads the detail and abilities from the repository',
    build: () => RecordDetailCubit(leads, 'lead-a', repository),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.detail?.data.name, 'Atlas opportunity');
      expect(cubit.state.detail?.abilities.transitions, [1, 5, 6]);
    },
  );

  blocTest<RecordDetailCubit, RecordDetailState>(
    'refreshes the record and abilities after an allowed move',
    build: () => RecordDetailCubit(leads, 'lead-a', repository),
    act: (cubit) async {
      await cubit.load();
      expect(await cubit.move(1), isTrue);
    },
    verify: (cubit) {
      expect(cubit.state.detail?.data.status, 1);
      expect(cubit.state.detail?.data.lockVersion, 2);
      expect(cubit.state.detail?.abilities.transitions, [0, 2, 5, 6]);
    },
  );

  blocTest<RecordDetailCubit, RecordDetailState>(
    'retains the old detail on conflict and replaces it on explicit reload',
    build: () => RecordDetailCubit(leads, 'lead-a', repository),
    act: (cubit) async {
      await cubit.load();
      await repository.update('leads', 'lead-a', {
        'name': 'Renamed',
      }, lockVersion: 1);
      expect(await cubit.move(1), isFalse);
      expect(cubit.state.actionFailure, isA<Conflict>());
      expect(cubit.state.detail?.data.name, 'Atlas opportunity');
      await cubit.load();
    },
    verify: (cubit) {
      expect(cubit.state.actionFailure, isNull);
      expect(cubit.state.detail?.data.name, 'Renamed');
    },
  );

  blocTest<RecordDetailCubit, RecordDetailState>(
    'enforces read-only abilities for a developer viewing leads',
    build: () => RecordDetailCubit(
      leads,
      'lead-a',
      detailTestRepository(
        behavior: MockBehavior(
          role: MockRole.developer,
          latency: Duration.zero,
        ),
      ),
    ),
    act: (cubit) async {
      await cubit.load();
      expect(await cubit.delete(), isFalse);
    },
    verify: (cubit) {
      expect(cubit.state.actionFailure, isA<Forbidden>());
      expect(cubit.state.detail?.abilities.edit, isFalse);
      expect(cubit.state.detail?.abilities.transitions, isEmpty);
    },
  );
}
