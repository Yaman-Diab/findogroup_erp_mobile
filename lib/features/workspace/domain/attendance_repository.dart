import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';

/// The signed-in employee's attendance.
///
/// A punch refused by the server comes back as `Err(Validation({'action': message}))`
/// (422 on `action`); the message is shown as it is. Business rules (cut-off,
/// leave, geofence, late) are decided by the server, never here.
abstract interface class AttendanceRepository {
  /// `GET /attendance/today`.
  Future<Result<AttendanceToday>> today();

  /// `POST /attendance/punch` with `Idempotency-Key`. The 200 body is not
  /// specified in `openapi.json`, so nothing is read from it: reload [today].
  Future<Result<void>> punch(PunchRequest request);

  /// Last seven days ending today. Rows are real (`recent` and `record` of
  /// `GET /attendance/today`); ratios and percent are FAKE (missing item 3).
  Future<Result<AttendanceWeek>> week();

  /// FAKE — not in the API (missing item 2).
  Future<Result<ShiftExtras>> shiftExtras();
}
