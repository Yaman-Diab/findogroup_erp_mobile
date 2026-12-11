import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/domain/today_models.dart';

/// Data behind the "Today" tab. Badge numbers (`GET /counts`) stay in
/// `CountsSource`; the shift card uses `AttendanceRepository`.
abstract interface class TodayRepository {
  /// `GET /home?collection=…`.
  Future<Result<HomeDesk>> home(HomeCollection collection);

  /// See [TodayCounts]: one FAKE call now, several list calls when wired.
  Future<Result<TodayCounts>> counts();

  /// `null` when the account may not view projects.
  Future<Result<FocusProject?>> focusProject();

  /// FAKE — not in the API (missing items 4–5).
  Future<Result<TodayExtras>> extras();
}
