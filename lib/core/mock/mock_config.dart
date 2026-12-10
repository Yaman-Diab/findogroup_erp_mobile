/// Settings for the in-memory mock "server" used while the app is UI-only
/// (user decision, 2026-12-08 — see STATUS.md → Direction).
///
/// Everything under a `data/mock_*` file is a stand-in for a Dio-backed
/// repository and must be replaced, not extended, when real wiring starts.
class MockConfig {
  const MockConfig({this.latency = const Duration(milliseconds: 450)});

  /// Simulated network delay so loading states are visible. Tests use zero.
  final Duration latency;

  static const MockConfig instant = MockConfig(latency: Duration.zero);

  Future<void> delay() => Future<void>.delayed(latency);
}
