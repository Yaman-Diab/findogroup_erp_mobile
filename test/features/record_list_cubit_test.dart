import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements RecordsRepository {}

void main() {
  late _Repository repository;
  late List<RecordQuery> queries;
  final leads = defaultEntityRegistry['leads']!;

  setUpAll(() => registerFallbackValue(const RecordQuery()));
  setUp(() {
    repository = _Repository();
    queries = [];
    when(() => repository.list('leads', any<RecordQuery>()))
        .thenAnswer((invocation) async {
          final query = invocation.positionalArguments[1] as RecordQuery;
          queries.add(query);
          return _page(query.page, name: query.q.isEmpty ? 'Alpha' : query.q);
        });
  });

  blocTest<RecordListCubit, RecordListState>(
    'loads and appends pages while merging row references',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
      await cubit.loadMore();
    },
    verify: (cubit) {
      expect(queries.map((query) => query.page), [1, 2]);
      expect(cubit.state.rows.map((row) => row.id), ['lead-1', 'lead-2']);
      expect(cubit.state.refs['campaigns']?.keys, ['campaign-1', 'campaign-2']);
      expect(cubit.state.hasMore, isFalse);
    },
  );

  blocTest<RecordListCubit, RecordListState>(
    'debounces the visible query and sends the last input only',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) {
      cubit.search('a');
      cubit.search('al');
      cubit.search(' alpha ');
    },
    wait: const Duration(milliseconds: 340),
    verify: (cubit) {
      expect(queries.single.q, 'alpha');
      expect(cubit.state.rows.single.name, 'alpha');
    },
  );

  blocTest<RecordListCubit, RecordListState>(
    'resets paging and preserves other filters when stage, mine and sort change',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
      await cubit.setStatuses({2});
      await cubit.setMine(true);
      await cubit.setSort('name', SortDirection.asc);
    },
    verify: (cubit) {
      expect(queries.map((query) => query.page), [1, 2, 1, 1, 1]);
      expect(cubit.state.query.mine, isTrue);
      expect(cubit.state.query.statuses, {2});
      expect(cubit.state.query.dir, SortDirection.asc);
      expect(cubit.state.rows.map((row) => row.id), ['lead-1']);
    },
  );

  blocTest<RecordListCubit, RecordListState>(
    'refresh replaces the appended rows and reloads page one',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
      await cubit.refresh();
    },
    verify: (cubit) {
      expect(queries.map((query) => query.page), [1, 2, 1]);
      expect(cubit.state.rows.single.id, 'lead-1');
      expect(cubit.state.refreshing, isFalse);
    },
  );

  blocTest<RecordListCubit, RecordListState>(
    'retains a typed failure and clears it when a retry succeeds',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) async {
      when(() => repository.list('leads', any<RecordQuery>()))
          .thenAnswer((_) async => const Err(Offline()));
      await cubit.load();
      expect(cubit.state.status, LoadStatus.failure);
      expect(cubit.state.failure, isA<Offline>());
      when(() => repository.list('leads', any<RecordQuery>()))
          .thenAnswer((_) async => _page(1));
      await cubit.load();
    },
    verify: (cubit) {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.failure, isNull);
    },
  );

  blocTest<RecordListCubit, RecordListState>(
    'ignores a page that finishes after an overlapping filter refresh',
    build: () => RecordListCubit(leads, repository),
    act: (cubit) async {
      final older = Completer<Result<RecordsPage>>();
      when(() => repository.list('leads', any<RecordQuery>()))
          .thenAnswer((invocation) {
            final query = invocation.positionalArguments[1] as RecordQuery;
            return query.statuses.isEmpty
                ? older.future
                : Future.value(_page(1, name: 'Filtered'));
          });
      final first = cubit.load();
      await cubit.setStatuses({1});
      older.complete(_page(1, name: 'Stale'));
      await first;
    },
    verify: (cubit) {
      expect(cubit.state.rows.single.name, 'Filtered');
      expect(cubit.state.query.statuses, {1});
    },
  );
}

Result<RecordsPage> _page(int index, {String name = 'Alpha'}) {
  return Ok(
    RecordsPage(
      data: [
        RecordDto({'id': 'lead-$index', 'name': name, 'status': 0}),
      ],
      refs: {
        'campaigns': {
          'campaign-$index': RecordRef(
            id: 'campaign-$index',
            code: 'CM-$index',
            name: name,
            status: 0,
          ),
        },
      },
      meta: PageMeta(total: 2, page: index, perPage: 1, lastPage: 2),
      canCreate: true,
    ),
  );
}
