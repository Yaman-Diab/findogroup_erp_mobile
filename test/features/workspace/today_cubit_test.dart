import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/workspace/data/fake_today_repository.dart';
import 'package:findo_erp/features/workspace/domain/today_models.dart';
import 'package:findo_erp/features/workspace/domain/today_repository.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/today_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FailingHome implements TodayRepository {
  _FailingHome(this._inner, {this.failHome = true, this.failExtras = false});

  final TodayRepository _inner;
  bool failHome;
  final bool failExtras;
  final requested = <HomeCollection>[];

  @override
  Future<Result<HomeDesk>> home(HomeCollection collection) {
    requested.add(collection);
    return failHome
        ? Future.value(const Err(Offline()))
        : _inner.home(collection);
  }

  @override
  Future<Result<TodayCounts>> counts() => _inner.counts();

  @override
  Future<Result<TodayExtras>> extras() =>
      failExtras ? Future.value(const Err(Server(500))) : _inner.extras();

  @override
  Future<Result<FocusProject?>> focusProject() => _inner.focusProject();
}

void main() {
  final fake = FakeTodayRepository(
    clock: FixedClock(DateTime(2026, 12, 11)),
    latency: Duration.zero,
  );

  test('employee loads tasks and no focus project', () async {
    final cubit = TodayCubit(fake, audience: TodayAudience.employee);
    await cubit.load();
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.desk?.collection, HomeCollection.tasks);
    expect(cubit.state.project, isNull);
    expect(cubit.state.counts?.tasksDueToday, 3);
    expect(cubit.state.extras?.weeklyActivity, hasLength(7));
    await cubit.close();
  });

  test('manager loads approvals and the focus project', () async {
    final cubit = TodayCubit(fake, audience: TodayAudience.manager);
    await cubit.load();
    expect(cubit.state.desk?.collection, HomeCollection.approvals);
    expect(cubit.state.project?.progress, 68);
    await cubit.close();
  });

  test('a failed optional section hides it, the tab still loads', () async {
    final repo = _FailingHome(fake, failHome: false, failExtras: true);
    final cubit = TodayCubit(repo, audience: TodayAudience.employee);
    await cubit.load();
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.extras, isNull);
    await cubit.close();
  });

  test(
    'home failure fails the tab; a preserved reload keeps content',
    () async {
      final repo = _FailingHome(fake);
      final cubit = TodayCubit(repo, audience: TodayAudience.employee);
      await cubit.load();
      expect(cubit.state.status, LoadStatus.failure);
      expect(cubit.state.failure, isA<Offline>());

      repo.failHome = false;
      await cubit.load();
      expect(cubit.state.status, LoadStatus.ready);

      repo.failHome = true;
      await cubit.load(preserve: true);
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.desk, isNotNull);
      expect(repo.requested.toSet(), {HomeCollection.tasks});
      await cubit.close();
    },
  );
}
