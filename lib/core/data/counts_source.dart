import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/result/result.dart';

abstract interface class CountsSource {
  Future<Result<NavCounts>> load();
}

final class NavCounts extends Equatable {
  const NavCounts({this.notifications = 0, this.approvals = 0});

  static const notificationsKey = 'notifications';
  static const approvalsKey = 'approvals';

  final int notifications;
  final int approvals;

  int forKey(String? key) => switch (key) {
    notificationsKey => notifications,
    approvalsKey => approvals,
    _ => 0,
  };

  @override
  List<Object?> get props => [notifications, approvals];
}

final class FakeCountsSource implements CountsSource {
  const FakeCountsSource();

  @override
  Future<Result<NavCounts>> load() async =>
      const Ok(NavCounts(notifications: 3, approvals: 2));
}
