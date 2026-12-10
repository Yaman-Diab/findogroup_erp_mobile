import 'package:findogroup_erp_mobile/core/events/record_change_bus.dart';
import 'package:findogroup_erp_mobile/core/l10n/locale_holder.dart';
import 'package:findogroup_erp_mobile/features/records/presentation/record_detail_cubit.dart';
import 'package:findogroup_erp_mobile/features/records/presentation/record_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_catalog.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  setUp(() => LocaleHolder.code = 'en');

  group('RecordListCubit', () {
    test('load → rows, then loadMore appends the next page', () async {
      final repo = newMockRecords();
      final cubit = RecordListCubit(
        repo,
        RecordChangeBus(),
        type: 'tickets',
        perPage: 2,
      );
      addTearDown(cubit.close);

      expect(cubit.state.loading, isTrue);
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(cubit.state.items, hasLength(4));
      expect(
        {for (final r in cubit.state.items) r.id},
        hasLength(4),
        reason: 'no duplicates',
      );
    });

    test('setStatus reloads with only that stage, null clears it', () async {
      final repo = newMockRecords();
      final cubit = RecordListCubit(repo, RecordChangeBus(), type: 'tickets');
      addTearDown(cubit.close);
      await cubit.load();
      final all = cubit.state.items.length;
      final stage = cubit.state.items.first.status;

      cubit.setStatus(stage);
      await settle();
      expect(cubit.state.status, stage);
      expect(cubit.state.items.every((r) => r.status == stage), isTrue);

      cubit.setStatus(null);
      await settle();
      expect(cubit.state.status, isNull);
      expect(cubit.state.items.length, all);
    });

    test('only a fresh result set bumps the generation', () async {
      final cubit = RecordListCubit(
        newMockRecords(),
        RecordChangeBus(),
        type: 'tickets',
        perPage: 2,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final first = cubit.state.generation;

      await cubit.refresh();
      await cubit.loadMore();
      expect(cubit.state.generation, first);

      cubit.setStatus(cubit.state.items.first.status);
      await settle();
      expect(cubit.state.generation, first + 1);
    });

    test('fixedStatuses scope the list (approvals tab)', () async {
      final repo = newMockRecords();
      final cubit = RecordListCubit(
        repo,
        RecordChangeBus(),
        type: 'creative',
        fixedStatuses: const [2],
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.items, isNotEmpty);
      expect(cubit.state.items.every((r) => r.status == 2), isTrue);
    });

    test('search is debounced and applies the query', () async {
      final repo = newMockRecords();
      final cubit = RecordListCubit(
        repo,
        RecordChangeBus(),
        type: 'tickets',
        searchDebounce: const Duration(milliseconds: 5),
      );
      addTearDown(cubit.close);
      await cubit.load();

      cubit.setQuery('zzz-no-such-record');
      await settle();
      expect(cubit.state.query, 'zzz-no-such-record');
      expect(cubit.state.items, isEmpty);
    });

    test('a write elsewhere refreshes the list through the bus', () async {
      final bus = RecordChangeBus();
      final repo = newMockRecords(bus: bus);
      final cubit = RecordListCubit(
        repo,
        bus,
        type: 'creative',
        fixedStatuses: const [2],
      );
      addTearDown(cubit.close);
      await cubit.load();
      final before = cubit.state.items.length;

      await repo.decide('creative', cubit.state.items.first.id, approve: true);
      await settle();
      expect(cubit.state.items.length, before - 1);
    });
  });

  group('RecordDetailCubit', () {
    test('load, comment, decide and failures land in state', () async {
      final repo = newMockRecords();
      final pending = await repo.list('creative', statuses: [2]);
      final id = pending.items.first.id;
      final cubit = RecordDetailCubit(repo, type: 'creative', id: id);
      addTearDown(cubit.close);

      expect(cubit.state.loading, isTrue);
      await cubit.load();
      expect(cubit.state.detail!.record.id, id);
      expect(cubit.state.detail!.abilities.approve, isTrue);

      expect(await cubit.addComment('looks good'), isTrue);
      expect(cubit.state.detail!.comments.first.body, 'looks good');

      expect(await cubit.decide(approve: true), isTrue);
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.detail!.record.status, 3);
      expect(cubit.state.detail!.abilities.approve, isFalse);

      // A second decision is refused; the message is kept for a snackbar and
      // the shown record does not change.
      expect(await cubit.decide(approve: true), isFalse);
      expect(cubit.state.actionFailure, isNotNull);
      expect(cubit.state.detail!.record.status, 3);
      cubit.actionFailureShown();
      expect(cubit.state.actionFailure, isNull);
    });

    test('comment ids stay unique past ten writes', () async {
      final repo = newMockRecords();
      final id = (await repo.list('tickets')).items.first.id;
      final cubit = RecordDetailCubit(repo, type: 'tickets', id: id);
      addTearDown(cubit.close);
      await cubit.load();
      for (var i = 0; i < 12; i++) {
        await cubit.addComment('note $i');
      }
      final comments = cubit.state.detail!.comments;
      expect({for (final c in comments) c.id}, hasLength(comments.length));
    });

    test('an unknown record is a full-screen failure', () async {
      final cubit = RecordDetailCubit(
        newMockRecords(),
        type: 'tickets',
        id: 'missing',
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.detail, isNull);
      expect(cubit.state.failure, isNotNull);
    });
  });
}
