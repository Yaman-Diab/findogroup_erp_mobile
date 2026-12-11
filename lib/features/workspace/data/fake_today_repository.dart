import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/domain/today_models.dart';
import 'package:findo_erp/features/workspace/domain/today_repository.dart';

/// MOCK of `GET /home` and the numbers of the "Today" tab. Responses are
/// written in the wire shape and parsed by the real `fromJson`, so a shape
/// mistake shows up here and not when the API is wired. All data is fictional.
final class FakeTodayRepository implements TodayRepository {
  FakeTodayRepository({
    this.clock = const SystemClock(),
    this.latency = const Duration(milliseconds: 250),
  });

  final Clock clock;
  Duration latency;

  @override
  Future<Result<HomeDesk>> home(HomeCollection collection) => _respond(() {
    final today = _ymd(clock.now());
    final recommended = switch (collection) {
      HomeCollection.tasks => [
        _brief('tasks', 1, 'TSK-1042', 'مراجعة عرض المورد', 1, today)
          ..['subtitle'] = 'بوابة العملاء',
        _brief('tasks', 2, 'TSK-1047', 'تحديث شاشة تسجيل الدخول', 0, today)
          ..['subtitle'] = 'تطبيق المتجر',
        _brief('tasks', 3, 'TSK-1051', 'إصلاح تقرير المبيعات', 1, null)
          ..['subtitle'] = 'بوابة العملاء',
      ],
      HomeCollection.approvals => [
        _brief(
          'timesheets',
          4,
          'TMS-0311',
          'اعتماد ساعات مشروع البوابة',
          1,
          today,
        )..addAll({
          'updated_at': '${today}T08:40:00+02:00',
          'amount': null,
          'requester': _id(90),
        }),
        _brief('leave', 5, 'LVE-0127', 'إجازة سنوية — سارة علي', 1, today)
          ..addAll({
            'updated_at': '${today}T08:05:00+02:00',
            'amount': null,
            'requester': _id(91),
          }),
      ],
      HomeCollection.requests => [
        _brief('creative', 6, 'CRV-0220', 'تصميم منشورات ديسمبر', 1, today),
      ],
      HomeCollection.projects => [
        _brief('projects', 7, 'PRJ-0012', 'بوابة العملاء', 1, null)
          ..['subtitle'] = 'شركة النخبة',
      ],
    };
    return Ok(
      HomeDesk.fromJson({
        'collection': collection.wire,
        'recommended': recommended,
        // PHP sends [] for an empty list or map; keep one list empty.
        'bookmarks': collection == HomeCollection.approvals
            ? <Object?>[]
            : [_brief('projects', 7, 'PRJ-0012', 'بوابة العملاء', 1, null)],
        'pending': 2, // matches FakeCountsSource.approvals
      }),
    );
  });

  @override
  Future<Result<TodayCounts>> counts() => _respond(
    // FAKE (item 6): one call standing in for four `meta.total` reads.
    () => const Ok(
      TodayCounts(
        tasksDueToday: 3,
        eventsToday: 2,
        activeProjects: 8,
        teamTasks: 12,
      ),
    ),
  );

  @override
  Future<Result<FocusProject?>> focusProject() => _respond(
    () => Ok(
      FocusProject(
        brief: Brief.fromJson(
          _brief('projects', 7, 'PRJ-0012', 'بوابة العملاء', 1, null),
        ),
        progress: 68,
      ),
    ),
  );

  @override
  Future<Result<TodayExtras>> extras() => _respond(
    // FAKE (items 4–5).
    () => const Ok(
      TodayExtras(recentFiles: 4, weeklyActivity: [52, 75, 62, 92, 46, 23, 34]),
    ),
  );

  Map<String, Object?> _brief(
    String type,
    int n,
    String code,
    String name,
    int status,
    String? date,
  ) => {
    'type': type,
    'id': _id(n),
    'code': code,
    'name': name,
    'status': status,
    'date': date,
  };

  /// 26-character, ULID-shaped mock id.
  static String _id(int n) => '01KDTODAY${n.toString().padLeft(17, '0')}';

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
      '-${d.day.toString().padLeft(2, '0')}';

  Future<Result<T>> _respond<T>(Result<T> Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return body();
  }
}
