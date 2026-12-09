import 'package:bloc_test/bloc_test.dart';
import 'package:findo_erp/app/shell/sidebar/nav_badges_cubit.dart';
import 'package:findo_erp/core/data/counts_source.dart';
import 'package:findo_erp/core/state/load_status.dart';

void main() {
  blocTest<NavBadgesCubit, NavBadgesState>(
    'loads both badge counts from the temporary source',
    build: () => NavBadgesCubit(const FakeCountsSource()),
    act: (cubit) => cubit.refresh(),
    expect: () => [
      const NavBadgesState(),
      const NavBadgesState(
        status: LoadStatus.ready,
        counts: NavCounts(notifications: 3, approvals: 2),
      ),
    ],
  );
}
