import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/data/fake_today_repository.dart';
import 'package:findo_erp/features/workspace/domain/today_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = FakeTodayRepository(
    clock: FixedClock(DateTime(2026, 12, 11)),
    latency: Duration.zero,
  );

  test('HomeDesk parses recommended rows, [] bookmarks and pending', () {
    final desk = HomeDesk.fromJson({
      'collection': 'approvals',
      'recommended': [
        {
          'type': 'leave',
          'id': '01KD00000000000000000000AA',
          'code': 'LVE-1',
          'name': 'Leave',
          'status': 1,
          'date': '2026-12-11',
          'updated_at': '2026-12-11T08:00:00+02:00',
          'amount': null,
          'requester': '01KD00000000000000000000BB',
        },
      ],
      'bookmarks': <Object?>[],
      'pending': 4,
    });
    expect(desk.collection, HomeCollection.approvals);
    expect(desk.recommended.single.requesterId, '01KD00000000000000000000BB');
    expect(desk.recommended.single.brief.date, DateTime(2026, 12, 11));
    expect(desk.bookmarks, isEmpty);
    expect(desk.pending, 4);
  });

  test('an unknown collection falls back to projects like the server', () {
    expect(HomeCollection.fromWire('whatever'), HomeCollection.projects);
  });

  test('mock home returns at most three rows per collection', () async {
    for (final collection in HomeCollection.values) {
      final result = (await repo.home(collection)) as Ok<HomeDesk>;
      expect(result.value.collection, collection);
      expect(result.value.recommended.length, lessThanOrEqualTo(3));
      for (final item in result.value.recommended) {
        expect(item.brief.id, hasLength(26));
      }
    }
  });

  test('counts, focus project and fake extras are available', () async {
    final counts = (await repo.counts()) as Ok<TodayCounts>;
    expect(counts.value.tasksDueToday, 3);
    final project = (await repo.focusProject()) as Ok<FocusProject?>;
    expect(project.value?.progress, inInclusiveRange(0, 100));
    final extras = (await repo.extras()) as Ok<TodayExtras>;
    expect(extras.value.weeklyActivity, hasLength(7));
  });
}
