import 'package:findo_erp/features/records/data/mock_session.dart';

final class MockBehavior {
  MockBehavior({
    this.latency = const Duration(milliseconds: 160),
    this.failNext = false,
    this.offline = false,
    this.role = MockRole.pm,
    this.sessionOverride,
  });

  Duration latency;
  bool failNext;
  bool offline;
  MockRole role;
  final MockSession? sessionOverride;

  MockSession get session => sessionOverride ?? MockSession.forRole(role);
}
