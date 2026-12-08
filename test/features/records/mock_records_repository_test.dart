import 'package:findogroup_erp_mobile/core/errors/failure.dart';
import 'package:findogroup_erp_mobile/core/events/record_change_bus.dart';
import 'package:findogroup_erp_mobile/core/l10n/locale_holder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_catalog.dart';

void main() {
  setUp(() => LocaleHolder.code = 'en');

  test('list returns rows, a refs index and page meta', () async {
    final repo = newMockRecords();
    final page = await repo.list('tickets', perPage: 2);

    expect(page.items, hasLength(2));
    expect(page.meta.page, 1);
    expect(page.meta.perPage, 2);
    expect(page.meta.total, greaterThan(2));
    expect(page.meta.hasMore, isTrue);
  });

  test('paging walks to the last page without repeating rows', () async {
    final repo = newMockRecords();
    final first = await repo.list('tickets', perPage: 2);
    final ids = {for (final r in first.items) r.id};
    for (var p = 2; p <= first.meta.lastPage; p++) {
      final next = await repo.list('tickets', perPage: 2, page: p);
      for (final r in next.items) {
        expect(ids.add(r.id), isTrue, reason: 'duplicate ${r.id}');
      }
    }
    expect(ids, hasLength(first.meta.total));
  });

  test('status filter returns only the requested stages', () async {
    final repo = newMockRecords();
    final all = await repo.list('tickets', perPage: 100);
    final wanted = all.items.first.status;
    final filtered =
        await repo.list('tickets', statuses: [wanted], perPage: 100);

    expect(filtered.items, isNotEmpty);
    expect(filtered.items.every((r) => r.status == wanted), isTrue);
    expect(filtered.meta.total, lessThanOrEqualTo(all.meta.total));
  });

  test('search matches code or name', () async {
    final repo = newMockRecords();
    final all = await repo.list('tickets', perPage: 100);
    final target = all.items.last;

    final byCode = await repo.list('tickets', query: target.code);
    expect(byCode.items.map((r) => r.id), contains(target.id));

    final none = await repo.list('tickets', query: 'zzz-no-such-record');
    expect(none.items, isEmpty);
    expect(none.meta.total, 0);
  });

  test('enum filters narrow campaigns to one platform', () async {
    final repo = newMockRecords();
    final tiktok =
        await repo.list('campaigns', filters: {'platform': 1}, perPage: 100);
    expect(tiktok.items.every((r) => r['platform'] == 1), isTrue);
  });

  test('unknown type and unknown id are 404s', () async {
    final repo = newMockRecords();
    expect(repo.list('nope'), throwsA(isA<NotFoundFailure>()));
    expect(repo.detail('tickets', 'missing'), throwsA(isA<NotFoundFailure>()));
  });

  group('approvals', () {
    test('a pending request can be approved once', () async {
      final bus = RecordChangeBus();
      final repo = newMockRecords(bus: bus);
      final pending = await repo.list('creative', statuses: [2], perPage: 100);
      expect(pending.items, isNotEmpty);
      final record = pending.items.first;

      final before = await repo.detail('creative', record.id);
      expect(before.abilities.approve, isTrue);
      expect(before.abilities.transitions, isEmpty,
          reason: 'no manual moves while a decision is pending');

      final events = <RecordChanged>[];
      bus.stream.listen(events.add);
      final after = await repo.decide('creative', record.id,
          approve: true, note: 'ok');

      expect(after.record.status, 3);
      expect(after.abilities.approve, isFalse);
      expect(after.activity.first.action, 'approved');
      await Future<void>.delayed(Duration.zero);
      expect(events.single.id, record.id);

      expect(
        repo.decide('creative', record.id, approve: true),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejecting moves to the reject stage', () async {
      final repo = newMockRecords();
      final pending = await repo.list('creative', statuses: [2], perPage: 100);
      final after =
          await repo.decide('creative', pending.items.first.id, approve: false);
      expect(after.record.status, 1);
    });
  });

  group('transitions', () {
    test('only catalog transitions are offered and accepted', () async {
      final repo = newMockRecords();
      final page = await repo.list('tasks', perPage: 100);
      final record = page.items.first;
      final detail = await repo.detail('tasks', record.id);

      for (final target in detail.abilities.transitions) {
        expect(target, isNot(record.status));
      }
      if (detail.abilities.transitions.isNotEmpty) {
        final to = detail.abilities.transitions.first;
        final moved = await repo.transition('tasks', record.id, to);
        expect(moved.record.status, to);
        expect(moved.activity.first.action, 'status');
      }
      // A stage outside the catalog's table is refused with a field error.
      expect(
        repo.transition('tasks', record.id, 99),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('comments', () {
    test('adding a comment shows it first, with the author', () async {
      final repo = newMockRecords(userName: 'Ziad');
      final page = await repo.list('tickets', perPage: 1);
      final id = page.items.single.id;

      final detail = await repo.addComment('tickets', id, '  hello  ');
      expect(detail.comments.first.body, 'hello');
      expect(detail.comments.first.authorName, 'Ziad');
    });

    test('an empty comment is a 422 on body', () async {
      final repo = newMockRecords();
      final page = await repo.list('tickets', perPage: 1);
      expect(
        repo.addComment('tickets', page.items.single.id, '   '),
        throwsA(
          isA<ValidationFailure>()
              .having((f) => f.firstError('body'), 'body', isNotNull),
        ),
      );
    });

    test('server messages follow the active language', () async {
      final repo = newMockRecords();
      LocaleHolder.code = 'ar';
      await expectLater(
        repo.detail('tickets', 'missing'),
        throwsA(
          isA<NotFoundFailure>()
              .having((f) => f.message, 'message', contains('غير موجود')),
        ),
      );
    });
  });
}
